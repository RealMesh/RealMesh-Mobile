import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/admin_answer.dart';
import '../models/known_node.dart';
import '../models/mesh_message.dart';
import '../models/private_channel.dart';
import '../models/realmesh_device.dart';
import '../models/trace_result.dart';
import '../models/range_test.dart';
import '../models/map_point.dart';
import '../models/mqtt_settings.dart';
import '../models/backbone_filter.dart';
import '../models/bulletin_board.dart';
import '../models/message_archive.dart';
import '../models/node_time.dart';
import '../models/node_priorities.dart';
import '../models/quick_messages.dart';
import '../models/packet_log.dart';
import '../models/waypoint.dart';
import '../models/node_settings.dart';
import '../models/network_stats.dart';
import '../models/node_status.dart';
import '../models/probe_result.dart';
import '../models/route_back.dart';
import '../models/static_route.dart';
import '../services/firmware_image.dart';
import '../services/frame_assembler.dart';
import '../services/location_service.dart';

class BluetoothProvider extends ChangeNotifier {
  static const String serviceUuid = '12345678-1234-1234-1234-123456789abc';
  static const String characteristicUuid = '87654321-4321-4321-4321-cba987654321';
  /// Firmware image chunks during an update (firmware 0.3.0 and later)
  static const String otaCharacteristicUuid = '87654322-4321-4321-4321-cba987654321';
  BluetoothCharacteristic? _otaCharacteristic;
  bool _updating = false;

  bool _isScanning = false;
  bool _isBluetoothEnabled = false;
  List<RealMeshDevice> _devices = [];
  RealMeshDevice? _connectedDevice;
  NodeStatus? _nodeStatus;
  String _lastError = '';

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<List<int>>? _valueSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  BluetoothCharacteristic? _characteristic;

  // Commands waiting for their answer, by request id
  final Map<String, Completer<Map<String, dynamic>?>> _pending = {};
  int _requestCounter = 0;

  // Message history (kept on the phone) and the node's known nodes
  static const String _messagesKey = 'realmesh_messages_v1';
  static const int _maxStoredMessages = 500;
  final List<MeshMessage> _messages = [];
  List<KnownNode> _knownNodes = [];
  final Map<int, Completer<TraceResult>> _traces = {};
  final Map<int, Completer<AdminAnswer>> _adminWaits = {};

  /// The range test started from this phone (kept after it ends, to look at)
  RangeTestSession? _rangeTest;
  RangeTestSession? get rangeTest => _rangeTest;

  // Long answers arrive in several BLE notifications
  final FrameAssembler _frames = FrameAssembler();

  // Node mailbox: the last event number seen from the connected node and
  // the node's boot id (the number restarts when the node does)
  int _inboxBoot = 0;
  int _inboxSeq = 0;
  bool _syncingInbox = false;
  bool _inboxMissed = false;

  // The phone's position is kept on the node for an SOS from its button
  Timer? _positionTimer;

  // Getters
  bool get isScanning => _isScanning;
  bool get isBluetoothEnabled => _isBluetoothEnabled;
  List<RealMeshDevice> get devices => List.unmodifiable(_devices);
  RealMeshDevice? get connectedDevice => _connectedDevice;
  NodeStatus? get nodeStatus => _nodeStatus;
  String get lastError => _lastError;
  bool get isConnected => _connectedDevice != null && _characteristic != null;

  /// True when the node had to drop events before the app fetched them
  /// (its mailbox keeps the last 32).
  bool get inboxMissed => _inboxMissed;

  List<MeshMessage> get messages => List.unmodifiable(_messages);
  List<MeshMessage> get publicMessages =>
      _messages.where((m) => m.isPublic).toList(growable: false);
  List<KnownNode> get knownNodes => List.unmodifiable(_knownNodes);

  /// Direct messages exchanged with one address, oldest first.
  List<MeshMessage> conversationWith(String address) =>
      _messages.where((m) => m.isDirect && m.peer == address).toList(growable: false);

  /// Messages of a private channel, oldest first.
  List<MeshMessage> channelMessages(String name) =>
      _messages.where((m) => m.channel == name).toList(growable: false);

  List<PrivateChannel> _channels = [];
  List<PrivateChannel> get channels => List.unmodifiable(_channels);
  int channelMaxLength = 0;

  /// Asks the node for its private channels. Null when it could not answer.
  Future<List<PrivateChannel>?> refreshChannels() =>
      _channelCommand('channels', const {});

  /// Joins a channel with its key, or makes a new one when [key] is null.
  Future<List<PrivateChannel>?> addChannel(String name, {String? key}) =>
      _channelCommand('addChannel', {'name': name, if (key != null) 'key': key.trim()});

  Future<List<PrivateChannel>?> removeChannel(String name) =>
      _channelCommand('removeChannel', {'name': name});

  Future<List<PrivateChannel>?> _channelCommand(String command, Map<String, dynamic> params) async {
    final response = await sendCommand(command, params);
    if (response == null || response['success'] != true) {
      if (response != null && command != 'channels') {
        _lastError = response['error']?.toString() ?? _lastError;
      }
      return null;
    }
    final data = response['data'];
    if (data is! Map) return null;
    final json = Map<String, dynamic>.from(data);
    _channels = PrivateChannel.listFromJson(json);
    channelMaxLength = (json['maxLength'] as num?)?.toInt() ?? 0;
    notifyListeners();
    return _channels;
  }

  // ---------------------------------------------------------------------
  // Remote administration

  List<String> _admins = [];
  /// Who may send admin commands to the connected node.
  List<String> get admins => List.unmodifiable(_admins);

  Future<List<String>?> refreshAdmins() => _adminListCommand('admins', const {});
  Future<List<String>?> addAdmin(String address) =>
      _adminListCommand('addAdmin', {'address': address.trim().toLowerCase()});
  Future<List<String>?> removeAdmin(String address) => _adminListCommand('removeAdmin', {'address': address});

  Future<List<String>?> _adminListCommand(String command, Map<String, dynamic> params) async {
    final response = await sendCommand(command, params);
    if (response == null || response['success'] != true) {
      if (response != null) _lastError = response['error']?.toString() ?? _lastError;
      notifyListeners();
      return null;
    }
    final data = response['data'];
    final list = data is Map ? data['admins'] : null;
    _admins = list is List ? list.map((e) => e.toString()).toList() : [];
    notifyListeners();
    return _admins;
  }

  /// Sends [command] (status, get, set KEY VALUE, reboot) to the node at
  /// [target] through the mesh and waits for its answer.
  Future<AdminAnswer> adminCommand(String target, String command) async {
    final response = await sendCommand('admin', {'to': target, 'cmd': command});
    if (response == null) return AdminAnswer(error: _lastError.isNotEmpty ? _lastError : 'no answer from the node');
    if (response['success'] != true) return AdminAnswer(error: response['error']?.toString() ?? 'refused');
    final data = response['data'];
    final tag = data is Map ? (data['tag'] as num?)?.toInt() ?? 0 : 0;
    final completer = _adminWaits[tag] = Completer<AdminAnswer>();
    try {
      // Key exchange and a few hops with retries can take a while
      return await completer.future.timeout(const Duration(minutes: 2));
    } on TimeoutException {
      return const AdminAnswer(error: 'timeout');
    } finally {
      _adminWaits.remove(tag);
    }
  }

  /// Addresses with a direct conversation, most recent first.
  List<String> get conversationPartners {
    final seen = <String>{};
    final result = <String>[];
    for (final m in _messages.reversed) {
      if (m.isDirect && seen.add(m.peer)) result.add(m.peer);
    }
    return result;
  }

  BluetoothProvider() {
    _initializeBluetooth();
    _loadMessages();
  }

  Future<void> _initializeBluetooth() async {
    // Check if Bluetooth is supported
    if (await FlutterBluePlus.isSupported == false) {
      _lastError = 'Bluetooth not supported by this device';
      notifyListeners();
      return;
    }

    // Request permissions immediately on init
    await requestPermissions();

    // Listen to Bluetooth state changes
    FlutterBluePlus.adapterState.listen((BluetoothAdapterState state) {
      _isBluetoothEnabled = state == BluetoothAdapterState.on;
      notifyListeners();
    });

    // Check current state
    _isBluetoothEnabled = await FlutterBluePlus.adapterState.first == BluetoothAdapterState.on;
    notifyListeners();
  }

  Future<bool> requestPermissions() async {
    if (await Permission.bluetoothScan.isDenied) {
      await Permission.bluetoothScan.request();
    }
    if (await Permission.bluetoothConnect.isDenied) {
      await Permission.bluetoothConnect.request();
    }
    if (await Permission.location.isDenied) {
      await Permission.location.request();
    }

    return await Permission.bluetoothScan.isGranted &&
           await Permission.bluetoothConnect.isGranted &&
           await Permission.location.isGranted;
  }

  Future<void> startScan() async {
    if (_isScanning) return;

    if (!_isBluetoothEnabled) {
      _lastError = 'Bluetooth is not enabled';
      notifyListeners();
      return;
    }

    if (!await requestPermissions()) {
      _lastError = 'Bluetooth permissions not granted';
      notifyListeners();
      return;
    }

    try {
      _devices.clear();
      _isScanning = true;
      _lastError = '';
      notifyListeners();

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 15),
        withServices: [Guid(serviceUuid)],
      );

      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        for (ScanResult result in results) {
          final device = RealMeshDevice.fromScanResult(result);
          
          // Check if device already exists in list
          final existingIndex = _devices.indexWhere((d) => d.id == device.id);
          if (existingIndex != -1) {
            _devices[existingIndex] = device; // Update with new RSSI
          } else {
            _devices.add(device);
          }
        }
        notifyListeners();
      });

      // Auto-stop scanning after timeout
      Timer(const Duration(seconds: 15), () {
        if (_isScanning) {
          stopScan();
        }
      });

    } catch (e) {
      _lastError = 'Failed to start scan: $e';
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<void> stopScan() async {
    if (!_isScanning) return;

    try {
      await FlutterBluePlus.stopScan();
      await _scanSubscription?.cancel();
      _scanSubscription = null;
      _isScanning = false;
      notifyListeners();
    } catch (e) {
      _lastError = 'Failed to stop scan: $e';
      notifyListeners();
    }
  }

  Future<bool> connectToDevice(RealMeshDevice device) async {
    if (_connectedDevice != null) {
      await disconnect();
    }

    try {
      _lastError = '';
      notifyListeners();

      await device.bluetoothDevice.connect(timeout: const Duration(seconds: 10));

      // The node only talks to a paired phone. Android shows its PIN dialog
      // here; iOS shows it by itself on the first secured read.
      if (Platform.isAndroid) {
        try {
          await device.bluetoothDevice.createBond(timeout: 90);
        } catch (e) {
          _lastError = 'pairing_failed';
          await device.bluetoothDevice.disconnect();
          notifyListeners();
          return false;
        }
      }

      // Discover services
      List<BluetoothService> services = await device.bluetoothDevice.discoverServices();

      // Find our service and characteristic
      for (BluetoothService service in services) {
        if (service.uuid.toString().toLowerCase() == serviceUuid.toLowerCase()) {
          _otaCharacteristic = null;
          for (final c in service.characteristics) {
            if (c.uuid.toString().toLowerCase() == otaCharacteristicUuid) _otaCharacteristic = c;
          }
          for (BluetoothCharacteristic characteristic in service.characteristics) {
            if (characteristic.uuid.toString().toLowerCase() == characteristicUuid.toLowerCase()) {
              _characteristic = characteristic;

              // Answers and notifications from the node arrive here.
              // onValueReceived only reports what the node sent, not our
              // own writes.
              if (characteristic.properties.notify) {
                await characteristic.setNotifyValue(true);
                _valueSubscription = characteristic.onValueReceived.listen((value) {
                  final text = _frames.add(value);
                  if (text != null) {
                    _handleCharacteristicData(text);
                  }
                });
              }

              _connectionSubscription = device.bluetoothDevice.connectionState.listen((state) {
                if (state == BluetoothConnectionState.disconnected && _connectedDevice == device) {
                  _clearConnection();
                  _lastError = 'Connection to the node was lost';
                  notifyListeners();
                }
              });

              _connectedDevice = device;
              notifyListeners();

              // Get initial status, what arrived while the phone was away
              // and the nodes the node already knows
              await getNodeStatus();
              await syncInbox();
              await refreshKnownNodes();
              // Older firmware has no channels and just says so
              await refreshChannels();

              // Give the node the phone's time (firmware 0.13.0; older
              // firmware says it doesn't know the command)
              unawaited(setNodeTimeFromPhone());

              // Keep the node's idea of where we are fresh (only if location
              // permission was already given; SOS asks for it)
              unawaited(sharePosition());
              _positionTimer?.cancel();
              _positionTimer = Timer.periodic(const Duration(minutes: 10), (_) => sharePosition());

              return true;
            }
          }
        }
      }

      _lastError = 'RealMesh service not found';
      await device.bluetoothDevice.disconnect();
      return false;

    } catch (e) {
      _lastError = 'Connection failed: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> disconnect() async {
    final device = _connectedDevice;
    if (device != null) {
      _clearConnection();
      try {
        await device.bluetoothDevice.disconnect();
      } catch (e) {
        debugPrint('Error disconnecting: $e');
      }
      notifyListeners();
    }
  }

  void _clearConnection() {
    _nodeTime = null;
    for (final entry in _traces.entries) {
      if (!entry.value.isCompleted) {
        entry.value.complete(TraceResult(id: entry.key, target: '', success: false));
      }
    }
    _traces.clear();
    _otaCharacteristic = null;
    _positionTimer?.cancel();
    _positionTimer = null;
    _valueSubscription?.cancel();
    _valueSubscription = null;
    _connectionSubscription?.cancel();
    _connectionSubscription = null;
    _connectedDevice = null;
    _characteristic = null;
    _nodeStatus = null;
    for (final pending in _pending.values) {
      if (!pending.isCompleted) pending.complete(null);
    }
    _pending.clear();
  }

  /// Sends a command and waits for the node's answer.
  ///
  /// Each command carries a request id ("rid") that the firmware echoes in
  /// its answer, so answers can't be mixed up with each other or with
  /// message and delivery notifications. Returns the whole answer
  /// ({"success": ..., "data": ..., "error": ...}) or null when the node
  /// did not answer in time or the phone is not connected.
  Future<Map<String, dynamic>?> sendCommand(String command, [Map<String, dynamic>? params]) async {
    final characteristic = _characteristic;
    if (characteristic == null) {
      _lastError = 'Not connected to device';
      notifyListeners();
      return null;
    }

    final rid = (++_requestCounter).toString();
    final completer = Completer<Map<String, dynamic>?>();
    _pending[rid] = completer;

    try {
      final commandJson = {
        'command': command,
        'rid': rid,
        if (params != null) ...params,
      };

      final bytes = utf8.encode(jsonEncode(commandJson));
      final mtu = _connectedDevice?.bluetoothDevice.mtuNow ?? 23;
      await characteristic.write(bytes, allowLongWrite: bytes.length > mtu - 3);

      final response = await completer.future.timeout(
        const Duration(seconds: 6),
        onTimeout: () => null,
      );
      if (response == null) {
        if (isConnected) {
          _lastError = 'The node did not answer "$command"';
          notifyListeners();
        }
        return null;
      }
      if (response['success'] != true) {
        _lastError = response['error']?.toString() ?? 'Command "$command" failed';
        notifyListeners();
      }
      return response;

    } catch (e) {
      _lastError = 'Failed to send command: $e';
      debugPrint('ERROR: Failed to send command: $e');
      notifyListeners();
      return null;
    } finally {
      _pending.remove(rid);
    }
  }

  void _handleCharacteristicData(String data) {
    final Map<String, dynamic> json;
    try {
      final decoded = jsonDecode(data);
      if (decoded is! Map<String, dynamic>) return;
      json = decoded;
    } catch (e) {
      // A notification longer than the BLE MTU arrives cut off.
      debugPrint('Error parsing data from node (${data.length} bytes): $e');
      return;
    }

    // Notifications the node sends on its own
    if (json.containsKey('type')) {
      _handleEvent(json);
      if (!_syncingInbox) _noteInboxSeq(json);
      return;
    }

    // Answer to a command
    if (!json.containsKey('success')) return;
    final rid = json['rid']?.toString() ?? '';
    Completer<Map<String, dynamic>?>? completer = _pending[rid];
    if (completer == null && rid.isEmpty && _pending.isNotEmpty) {
      // Older firmware doesn't echo the request id: give the answer to the
      // oldest waiting command.
      completer = _pending.values.first;
    }
    if (completer != null && !completer.isCompleted) {
      completer.complete(json);
    }
  }

  // ---------------------------------------------------------------------
  // Messages

  /// Handles one event from the node, live or fetched from its mailbox.
  /// [receivedAt] is when the node got it, for events fetched later.
  void _handleEvent(Map<String, dynamic> json, {DateTime? receivedAt}) {
    switch (json['type']) {
      case 'message':
        _onMessageNotification(json, receivedAt: receivedAt);
        break;
      case 'delivery':
        _onDeliveryNotification(json);
        break;
      case 'battery':
        // The node's battery fell low or recovered: refresh the status that
        // the home screen shows
        if (receivedAt == null) unawaited(getNodeStatus());
        break;
      case 'trace':
        final result = TraceResult.fromJson(json);
        final waiting = _traces.remove(result.id);
        if (waiting != null && !waiting.isCompleted) waiting.complete(result);
        break;
      case 'adminReply':
        final waiting = _adminWaits.remove((json['tag'] as num?)?.toInt() ?? 0);
        if (waiting != null && !waiting.isCompleted) waiting.complete(AdminAnswer.fromEvent(json));
        break;
      case 'rangeProbe':
        _onRangeProbe(json, receivedAt: receivedAt);
        break;
      case 'rangeTest':
        final session = _rangeTest;
        if (session != null && json['target'] == session.target) {
          session.summary = RangeTestSummary.fromJson(json);
          session.active = false;
          session.stopped = json['stopped'] == true;
          notifyListeners();
        }
        break;
      case 'key':
        _onKeyEvent(json);
        break;
      case 'probe':
        _lastProbe = ProbeResult.fromJson(json, at: receivedAt);
        _probeUntil = null;
        notifyListeners();
        break;
      case 'nameTaken':
        // Another node holds our name: the status carries the details
        if (receivedAt == null) unawaited(getNodeStatus());
        onNameTaken?.call(json['address']?.toString() ?? '');
        break;
      case 'routeBack':
        // A node the mesh lost can be reached again (firmware 0.9.0)
        final peer = _routeBack.record(json, now: receivedAt);
        if (peer != null) {
          // Only worth a notification when something to it failed
          if (failedTo(peer).isNotEmpty) onRouteBack?.call(peer);
          notifyListeners();
        }
        break;
      case 'quickSent':
        // The node sent one of its quick messages, from its button or for us
        _addQuickSent(json, at: receivedAt);
        break;
      case 'waypoint':
        final fresh = waypointBook.apply(json, ownAddress: _nodeStatus?.address ?? '');
        if (fresh != null) onNewWaypoint?.call(fresh);
        notifyListeners();
        break;
      case 'neighbours':
        final report = NeighbourReport.fromJson(json, at: receivedAt);
        if (report != null) {
          neighbourReports[report.from] = report;
          notifyListeners();
        }
        break;
      case 'sos':
        // The node's button sent an SOS
        _addOwnSos((json['id'] as num?)?.toInt() ?? 0, json['message']?.toString() ?? 'SOS',
            at: receivedAt);
        break;
    }
  }

  // ---------------------------------------------------------------------
  // Encryption keys

  final Set<String> _changedKeys = {};
  final Set<String> _noKeyAnswer = {};

  /// Nodes whose key changed: their messages are refused until the user
  /// compares the security code and accepts the new key.
  bool keyChanged(String peer) => _changedKeys.contains(peer);

  /// The node asked [peer] for its key and got no answer.
  bool keyNoAnswer(String peer) => _noKeyAnswer.contains(peer);

  /// Called for every key event; the notification service listens here.
  void Function(String peer, String event)? onKeyEvent;

  void _onKeyEvent(Map<String, dynamic> json) {
    final peer = json['peer']?.toString() ?? '';
    if (peer.isEmpty) return;
    switch (json['event']) {
      case 'learned':
        _changedKeys.remove(peer);
        _noKeyAnswer.remove(peer);
        break;
      case 'changed':
        _changedKeys.add(peer);
        break;
      case 'noAnswer':
        _noKeyAnswer.add(peer);
        break;
      default:
        return;
    }
    onKeyEvent?.call(peer, json['event'].toString());
    notifyListeners();
  }

  /// The security code for [address] and this node's own key fingerprint.
  /// [forget] drops the stored key (after a key change), [request] asks
  /// the node for its key now. Null when the node refused.
  Future<SecurityInfo?> securityInfo(String address, {bool forget = false, bool request = false}) async {
    final response = await sendCommand('security', {
      'address': address,
      if (forget) 'forget': true,
      if (request) 'request': true,
    });
    final data = response?['data'];
    if (response?['success'] != true || data is! Map) return null;
    if (forget) {
      _changedKeys.remove(address);
      notifyListeners();
    }
    if (request) _noKeyAnswer.remove(address);
    return SecurityInfo.fromJson(Map<String, dynamic>.from(data));
  }

  void _addQuickSent(Map<String, dynamic> json, {DateTime? at}) {
    final message = quickSentMessage(json, ownAddress: _nodeStatus?.address ?? '', at: at);
    // The answer to sendQuick and the event both carry the same id
    if (message.id != 0 &&
        _messages.any((m) => m.isOutgoing && m.id == message.id && m.text == message.text)) {
      return;
    }
    _messages.add(message);
    _trimAndSaveMessages();
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Quick messages (firmware 0.14.0)

  /// The texts the node's button sends, or null when the node is older
  /// than 0.14.0 or refused.
  Future<QuickMessages?> getQuickMessages() async {
    final response = await sendCommand('quickMessages');
    final data = response?['data'];
    if (response?['success'] != true || data is! Map) return null;
    return QuickMessages.fromJson(Map<String, dynamic>.from(data));
  }

  /// Saves [texts] on the node, or its own texts with [reset]. Throws with
  /// the node's reason when it refuses.
  Future<QuickMessages> saveQuickMessages(List<String> texts, {bool reset = false}) async {
    final response =
        await sendCommand('setQuickMessages', reset ? {'reset': true} : {'texts': texts});
    final data = response?['data'];
    if (response?['success'] != true || data is! Map) {
      throw Exception(response?['error']?.toString() ?? _lastError);
    }
    return QuickMessages.fromJson(Map<String, dynamic>.from(data));
  }

  /// Has the node send its quick message number [index] to [to] (empty for
  /// svet). The message shows in the history like any other.
  Future<SendResult> sendQuick(int index, {String to = ''}) async {
    final response = await sendCommand('sendQuick', {'index': index, if (to.isNotEmpty) 'to': to});
    final data = response?['data'];
    if (response?['success'] != true || data is! Map) {
      return SendResult.failed(response?['error']?.toString() ?? _lastError);
    }
    final map = Map<String, dynamic>.from(data);
    _addQuickSent(map);
    return SendResult.ok((map['id'] as num?)?.toInt() ?? 0);
  }

  void _addOwnSos(int id, String text, {DateTime? at}) {
    if (id != 0 && _messages.any((m) => m.isOutgoing && m.isEmergency && m.id == id)) return;
    _messages.add(MeshMessage(
      id: id,
      from: _nodeStatus?.address ?? '',
      to: 'svet',
      text: text,
      isPublic: true,
      isOutgoing: true,
      isEmergency: true,
      timestamp: at ?? DateTime.now(),
      status: MessageStatus.broadcast,
    ));
    _trimAndSaveMessages();
    notifyListeners();
  }

  /// Sends the phone's position to the node. With [ask] the user is asked
  /// for location permission if needed. Returns false if no position.
  Future<bool> sharePosition({bool ask = false}) async {
    if (!isConnected) return false;
    final position = await LocationService.current(ask: ask);
    if (position == null || !isConnected) return false;
    final response = await sendCommand('position', {
      'lat': double.parse(position.latitude.toStringAsFixed(6)),
      'lon': double.parse(position.longitude.toStringAsFixed(6)),
    });
    return response?['success'] == true;
  }

  /// Sends an SOS to everyone through the node, with the phone's position.
  /// [SosResult.withPosition] says whether a position could be included.
  Future<SosResult> sendSos() async {
    final hasPosition = await sharePosition(ask: true);
    final response = await sendCommand('sos');
    if (response?['success'] != true) {
      return SosResult(ok: false, withPosition: hasPosition,
          error: response?['error']?.toString() ?? _lastError);
    }
    final data = response!['data'];
    final id = data is Map ? (data['id'] as num?)?.toInt() ?? 0 : 0;
    final text = data is Map ? data['text']?.toString() ?? 'SOS' : 'SOS';
    _addOwnSos(id, text);
    return SosResult(ok: true, withPosition: hasPosition);
  }

  void _noteInboxSeq(Map<String, dynamic> json) {
    final seq = (json['seq'] as num?)?.toInt();
    final boot = (json['boot'] as num?)?.toInt();
    if (seq == null || boot == null) return;
    if (boot != _inboxBoot) {
      _inboxBoot = boot;
      _inboxSeq = seq;
    } else if (seq > _inboxSeq) {
      _inboxSeq = seq;
    }
    _saveInboxPosition();
  }

  String? get _inboxKey {
    final address = _nodeStatus?.address;
    return address == null || address.isEmpty ? null : 'realmesh_inbox_$address';
  }

  Future<void> _loadInboxPosition() async {
    _inboxBoot = 0;
    _inboxSeq = 0;
    final key = _inboxKey;
    if (key == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _inboxBoot = (json['boot'] as num?)?.toInt() ?? 0;
      _inboxSeq = (json['seq'] as num?)?.toInt() ?? 0;
    } catch (e) {
      debugPrint('Could not load mailbox position: $e');
    }
  }

  Future<void> _saveInboxPosition() async {
    final key = _inboxKey;
    if (key == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode({'boot': _inboxBoot, 'seq': _inboxSeq}));
    } catch (e) {
      debugPrint('Could not save mailbox position: $e');
    }
  }

  /// Fetches the events the node kept while the phone was away: messages
  /// that arrived and delivery reports. Asks one event at a time (BLE
  /// answers are small) until the node says nothing remains.
  Future<int> syncInbox() async {
    if (!isConnected || _syncingInbox) return 0;
    _syncingInbox = true;
    var fetched = 0;
    try {
      await _loadInboxPosition();
      var since = _inboxSeq;
      var boot = _inboxBoot;
      for (var i = 0; i < 64; i++) {
        final response = await sendCommand('inbox', {'since': since, 'boot': boot});
        final data = response?['data'];
        if (response?['success'] != true || data is! Map<String, dynamic>) {
          break; // older firmware has no mailbox
        }
        final nodeBoot = (data['boot'] as num?)?.toInt() ?? 0;
        if (nodeBoot != boot) {
          // The node restarted: its numbers start over
          boot = nodeBoot;
          since = 0;
        }
        if (data['missed'] == true) _inboxMissed = true;

        final item = data['item'];
        if (item is! Map) break;
        final event = Map<String, dynamic>.from(item);
        final uptime = (data['uptime'] as num?)?.toInt();
        final at = (event['timestamp'] as num?)?.toInt();
        DateTime? receivedAt;
        if (uptime != null && at != null && at <= uptime) {
          receivedAt = DateTime.now().subtract(Duration(seconds: uptime - at));
        }
        _handleEvent(event, receivedAt: receivedAt);
        fetched++;

        since = (event['seq'] as num?)?.toInt() ?? since;
        if (boot != _inboxBoot || since > _inboxSeq) {
          _inboxBoot = boot;
          _inboxSeq = since;
          await _saveInboxPosition();
        }
        if (((data['remaining'] as num?)?.toInt() ?? 0) == 0) break;
      }
      if (_inboxBoot != boot) {
        // Nothing waiting, but remember the new boot id
        _inboxBoot = boot;
        _inboxSeq = since;
        await _saveInboxPosition();
      }
    } finally {
      _syncingInbox = false;
    }
    return fetched;
  }

  void _onMessageNotification(Map<String, dynamic> json, {DateTime? receivedAt}) {
    final message = MeshMessage.fromNotification(json, _nodeStatus?.address ?? '',
        receivedAt: receivedAt);

    // The node shows each message once, but an app reconnect or a repeated
    // notification must not list it twice.
    final duplicate = _messages.any((m) =>
        !m.isOutgoing && m.id == message.id && m.id != 0 && m.from == message.from);
    if (duplicate) return;

    // Messages fetched from the node's mailbox can be older than ones
    // already shown, so keep the list in time order
    var index = _messages.length;
    while (index > 0 && _messages[index - 1].timestamp.isAfter(message.timestamp)) {
      index--;
    }
    _messages.insert(index, message);
    _trimAndSaveMessages();
    notifyListeners();
    onNewMessage?.call(message);
  }

  /// Called for every new received message; the notification service listens here.
  void Function(MeshMessage message)? onNewMessage;

  void _onDeliveryNotification(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt();
    if (id == null) return;
    final report = json['status']?.toString();

    for (final m in _messages.reversed) {
      if (m.isOutgoing && m.id == id) {
        final next = MeshMessage.afterDeliveryReport(m.status, report);
        if (next == m.status) return;
        m.status = next;
        _saveMessages();
        notifyListeners();
        return;
      }
    }
  }

  Future<void> _loadMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_messagesKey);
      if (raw == null) return;
      final list = jsonDecode(raw) as List<dynamic>;
      _messages
        ..clear()
        ..addAll(list.map((e) => MeshMessage.fromJson(Map<String, dynamic>.from(e as Map))));
      notifyListeners();
    } catch (e) {
      debugPrint('Could not load message history: $e');
    }
  }

  void _trimAndSaveMessages() {
    if (_messages.length > _maxStoredMessages) {
      _messages.removeRange(0, _messages.length - _maxStoredMessages);
    }
    _saveMessages();
  }

  Future<void> _saveMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_messagesKey, jsonEncode(_messages.map((m) => m.toJson()).toList()));
    } catch (e) {
      debugPrint('Could not save message history: $e');
    }
  }

  Future<void> clearMessages() async {
    _messages.clear();
    await _saveMessages();
    notifyListeners();
  }

  // Convenience methods for specific commands
  Future<NodeStatus?> getNodeStatus() async {
    final response = await sendCommand('status');
    final data = response?['data'];
    if (response?['success'] == true && data is Map<String, dynamic>) {
      _nodeStatus = NodeStatus.fromJson(data);
      notifyListeners();
    }
    return _nodeStatus;
  }

  /// Asks the node for every node it knows. The firmware answers a few
  /// nodes at a time (a BLE answer is limited by the MTU), so this pages
  /// with "offset" until all have arrived.
  Future<List<KnownNode>?> refreshKnownNodes() async {
    final nodes = <KnownNode>[];
    var offset = 0;
    while (true) {
      final response = await sendCommand('nodes', {'offset': offset});
      final data = response?['data'];
      if (response?['success'] != true || data is! Map<String, dynamic>) {
        return null;
      }
      final page = (data['nodes'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((n) => KnownNode.fromJson(Map<String, dynamic>.from(n)))
          .toList();
      nodes.addAll(page);
      final count = (data['count'] as num?)?.toInt() ?? nodes.length;
      offset += page.length;
      if (page.isEmpty || offset >= count || offset >= 200) break;
    }
    _knownNodes = nodes;
    notifyListeners();
    return nodes;
  }

  Future<List<KnownNode>?> getKnownNodes() => refreshKnownNodes();

  /// Sends a failed direct message again. The new copy takes the old one's
  /// place at the end of the conversation.
  Future<SendResult> retryMessage(MeshMessage failed) async {
    final result = await sendMessage(failed.to, failed.text, important: failed.isImportant);
    if (result.ok) {
      _messages.remove(failed);
      _saveMessages();
      notifyListeners();
    }
    return result;
  }

  /// Sends a message to an address, or to the public channel with "svet".
  ///
  /// The node only queues it; for direct messages a delivery notification
  /// later turns the message's status into delivered or failed.
  ///
  /// [important] asks the mesh to send a direct message ahead of ordinary
  /// traffic; it is ignored for svet and channels.
  Future<SendResult> sendMessage(String targetAddress, String message,
      {bool important = false}) async {
    final isEveryone =
        targetAddress == 'svet' || targetAddress == '@' || targetAddress.startsWith('#');
    final markImportant = important && !isEveryone;
    final response = await sendCommand('send', {
      'address': targetAddress,
      'message': message,
      if (markImportant) 'important': true,
    });
    if (response == null) {
      return SendResult.failed(_lastError);
    }
    if (response['success'] != true) {
      return SendResult.failed(response['error']?.toString() ?? _lastError);
    }

    final data = response['data'];
    final id = data is Map ? (data['id'] as num?)?.toInt() ?? 0 : 0;
    final isPublic = targetAddress == 'svet' || targetAddress == '@';
    final channel = targetAddress.startsWith('#') ? targetAddress.substring(1) : null;
    final encrypted = data is Map && data['encrypted'] == true;

    _messages.add(MeshMessage(
      id: id,
      from: _nodeStatus?.address ?? '',
      to: isPublic ? 'svet' : targetAddress,
      text: message,
      isPublic: isPublic,
      isOutgoing: true,
      isEncrypted: encrypted,
      channel: channel,
      // A node older than 0.8.0 ignores the flag and doesn't echo it
      isImportant: markImportant && data is Map && data['important'] == true,
      timestamp: DateTime.now(),
      // Messages to everyone (svet or a channel) have no receipt
      status: isPublic || channel != null ? MessageStatus.broadcast : MessageStatus.queued,
    ));
    _trimAndSaveMessages();
    notifyListeners();
    return SendResult.ok(id, waitingForKey: data is Map && data['waitingForKey'] == true);
  }

  /// Asks the node for the path to [target] and the signal on every hop.
  /// Completes when the answer comes or the node gives up; null when the
  /// node refused (see [lastError]).
  Future<TraceResult?> traceRoute(String target) async {
    final response = await sendCommand('trace', {'target': target});
    final data = response?['data'];
    if (response?['success'] != true || data is! Map) return null;
    final id = (data['id'] as num?)?.toInt() ?? 0;
    final completer = _traces[id] = Completer<TraceResult>();
    try {
      // The node reports a timeout itself; this only covers a lost connection
      return await completer.future.timeout(const Duration(minutes: 3));
    } on TimeoutException {
      return TraceResult(id: id, target: target, success: false);
    } finally {
      _traces.remove(id);
    }
  }

  /// True when the connected node can take a firmware update over Bluetooth.
  bool get supportsFirmwareUpdate => _otaCharacteristic != null;
  bool get isUpdatingFirmware => _updating;

  /// Sends a firmware image to the node, which checks it and restarts into
  /// it. [onProgress] gets 0..1. Returns null on success, or the error.
  Future<String?> updateFirmware(Uint8List image, void Function(double progress) onProgress) async {
    final ota = _otaCharacteristic;
    if (ota == null) return 'This node can not be updated over Bluetooth';
    if (_updating) return 'An update is already running';
    _updating = true;
    notifyListeners();
    try {
      final begin = await sendCommand('otaBegin', {'size': image.length, 'md5': FirmwareImage.md5Hex(image)});
      if (begin?['success'] != true) return begin?['error']?.toString() ?? _lastError;

      // One chunk per write; with a response, so each chunk is in the
      // node's flash before the next is sent
      final mtu = _connectedDevice?.bluetoothDevice.mtuNow ?? 23;
      final chunkSize = (mtu - 3).clamp(20, 509);
      var sent = 0;
      var lastReport = -1;
      for (final chunk in FirmwareImage.chunks(image, chunkSize)) {
        if (!isConnected) return 'Connection to the node was lost';
        await ota.write(chunk, withoutResponse: false);
        sent += chunk.length;
        final percent = sent * 100 ~/ image.length;
        if (percent != lastReport) {
          lastReport = percent;
          onProgress(sent / image.length);
        }
      }

      final end = await sendCommand('otaEnd');
      if (end?['success'] != true) return end?['error']?.toString() ?? _lastError;
      return null;
    } catch (e) {
      if (isConnected) unawaited(sendCommand('otaAbort'));
      return 'Update failed: $e';
    } finally {
      _updating = false;
      notifyListeners();
    }
  }

  /// What can be changed on the node (name, role, power, radio profile).
  Future<NodeSettings?> getNodeSettings() async {
    final response = await sendCommand('settings');
    final data = response?['data'];
    if (response?['success'] == true && data is Map<String, dynamic>) {
      return NodeSettings.fromJson(data);
    }
    return null;
  }

  /// Changes any of: 'txPower' (int), 'stationary' (bool), 'radioProfile'
  /// ('long', 'medium', 'fast'). Returns the error, or null when stored.
  Future<String?> applyNodeSettings(Map<String, dynamic> changes) async {
    final response = await sendCommand('setSettings', changes);
    if (response?['success'] == true) {
      unawaited(getNodeStatus());
      return null;
    }
    return response?['error']?.toString() ?? _lastError;
  }

  /// The connected node and every node that told it its battery or position,
  /// or null if the node's firmware has no map.
  Future<MeshMap?> fetchMap() async {
    MapPoint? self;
    final nodes = <MapPoint>[];
    var offset = 0;
    for (var page = 0; page < 10; page++) {
      final response = await sendCommand('map', {'offset': offset});
      final data = response?['data'];
      if (response?['success'] != true || data is! Map<String, dynamic>) {
        return page == 0 ? null : MeshMap(self: self, nodes: nodes);
      }
      final s = data['self'];
      if (s is Map<String, dynamic>) self = MapPoint.fromJson(s, isSelf: true);
      final list = data['nodes'];
      if (list is List) {
        for (final n in list) {
          if (n is Map<String, dynamic>) nodes.add(MapPoint.fromJson(n));
        }
      }
      final count = (data['count'] as num?)?.toInt() ?? 0;
      final got = list is List ? list.length : 0;
      offset += got;
      if (got == 0 || offset >= count) break;
    }
    return MeshMap(self: self, nodes: nodes);
  }

  /// Asks the node to send its battery and (if shared) position to the
  /// nodes nearby now. Returns the node's error, or null.
  // ---------------------------------------------------------------------
  // Waypoints and neighbour info (firmware 0.15.0+)

  /// The waypoints the node knows, kept up to date from its events
  final WaypointBook waypointBook = WaypointBook();

  /// Neighbour lists other nodes sent back, by their address
  final Map<String, NeighbourReport> neighbourReports = {};

  /// Called for a waypoint someone else shared that we had not seen
  void Function(Waypoint waypoint)? onNewWaypoint;

  /// Reloads the node's waypoints. False when the node does not know them
  /// (firmware before 0.15.0).
  Future<bool> loadWaypoints() async {
    final response = await sendCommand('waypoints');
    final data = response?['data'];
    if (response?['success'] != true || data is! Map) return false;
    waypointBook.replaceFrom(Map<String, dynamic>.from(data));
    notifyListeners();
    return true;
  }

  /// Shares a place. [to] is '' for svet, '#name' for a channel or an
  /// address; [id] moves an own waypoint. Returns the node's error or null.
  Future<String?> sendWaypoint({
    required double latitude,
    required double longitude,
    required String name,
    String note = '',
    String to = '',
    int? id,
    int? expiresMinutes,
  }) async {
    final response = await sendCommand('sendWaypoint', {
      'lat': latitude,
      'lon': longitude,
      'name': name.trim(),
      if (note.trim().isNotEmpty) 'note': note.trim(),
      if (to.isNotEmpty) 'to': to,
      'id': ?id,
      'expiresMin': ?expiresMinutes,
    });
    if (response?['success'] == true) return null;
    return response?['error']?.toString() ?? _lastError;
  }

  /// Deletes an own waypoint everywhere it was sent. Returns the error or null.
  Future<String?> deleteWaypoint(int id) async {
    final response = await sendCommand('deleteWaypoint', {'id': id});
    if (response?['success'] == true) return null;
    return response?['error']?.toString() ?? _lastError;
  }

  /// Asks [address] which nodes it hears; the answer comes as a
  /// "neighbours" event. Returns the error or null.
  Future<String?> askNeighbours(String address) async {
    final response = await sendCommand('askNeighbours', {'address': address});
    if (response?['success'] == true) return null;
    return response?['error']?.toString() ?? _lastError;
  }

  /// The node's own neighbours and whether it answers others; [on] changes
  /// that. Null on firmware before 0.15.0.
  Future<NeighbourInfoState?> neighbourInfo({bool? on}) async {
    final response = await sendCommand('neighbourInfo', {'on': ?on});
    final data = response?['data'];
    if (response?['success'] != true || data is! Map) return null;
    final state = NeighbourInfoState.fromJson(Map<String, dynamic>.from(data), ownAddress: _nodeStatus?.address ?? '');
    if (state != null) {
      neighbourReports[state.own.from] = state.own;
      notifyListeners();
    }
    return state;
  }

  /// Reads the node's packet log (firmware 0.16.0): entries after [since]
  /// (oldest first), or the newest ones without it. [on] switches logging,
  /// [clear] empties it. Null on older firmware or when the read failed.
  Future<PacketLogPage?> packetLog({int? since, int limit = 20, bool? on, bool clear = false}) async {
    final response = await sendCommand('packetLog', {
      'since': ?since,
      'limit': limit,
      'on': ?on,
      if (clear) 'clear': true,
    });
    final data = response?['data'];
    if (response?['success'] != true || data is! Map) return null;
    return PacketLogPage.fromJson(Map<String, dynamic>.from(data));
  }

  Future<String?> announceNow() async {
    final response = await sendCommand('announce');
    if (response?['success'] == true) return null;
    return response?['error']?.toString() ?? _lastError;
  }

  /// Asks a backbone node nearby for the public messages the node missed.
  /// They arrive later as ordinary message notifications. Returns the
  /// node's error, or null.
  Future<String?> requestMissedMessages() async {
    final response = await sendCommand('history');
    if (response?['success'] == true) return null;
    return response?['error']?.toString() ?? _lastError;
  }

  /// MQTT bridge settings and state, or null if the node has no bridge.
  Future<MqttSettings?> getMqttSettings() async {
    final response = await sendCommand('mqtt');
    final data = response?['data'];
    if (response?['success'] == true && data is Map<String, dynamic>) {
      return MqttSettings.fromJson(data);
    }
    return null;
  }

  /// Stores MQTT settings. Returns the new settings, or throws the node's error.
  Future<MqttSettings> applyMqttSettings(Map<String, dynamic> changes) async {
    final response = await sendCommand('setMqtt', changes);
    final data = response?['data'];
    if (response?['success'] == true && data is Map<String, dynamic>) {
      return MqttSettings.fromJson(data);
    }
    throw response?['error']?.toString() ?? _lastError;
  }

  /// Stores a new name; the node uses it after a restart.
  Future<String?> changeNodeName(String name, String subdomain) async {
    final response = await sendCommand('changeName', {'nodeId': name, 'subdomain': subdomain});
    return response?['success'] == true ? null : (response?['error']?.toString() ?? _lastError);
  }

  void _onRangeProbe(Map<String, dynamic> json, {DateTime? receivedAt}) {
    final session = _rangeTest;
    if (session == null || json['target'] != session.target) return;
    final probe = RangeProbe.fromJson(json, at: receivedAt);
    session.probes.add(probe);
    session.summary = RangeTestSummary.fromJson(json);
    notifyListeners();
    // Note where the phone was, without asking for permission here
    final index = session.probes.length - 1;
    unawaited(LocationService.current().then((pos) {
      if (pos != null && index < session.probes.length) {
        session.probes[index] = session.probes[index].withPosition(pos.latitude, pos.longitude);
        notifyListeners();
      }
    }));
  }

  /// Starts a range test on the node. Returns the error, or null.
  Future<String?> startRangeTest(String target, int count, int intervalSeconds) async {
    final response = await sendCommand('rangeTest', {
      'target': target,
      'count': count,
      'interval': intervalSeconds,
    });
    if (response?['success'] != true) {
      return response?['error']?.toString() ?? _lastError;
    }
    final data = response?['data'];
    _rangeTest = RangeTestSession(
      target: target,
      count: data is Map ? (data['count'] as num?)?.toInt() ?? count : count,
      intervalSeconds: data is Map ? (data['interval'] as num?)?.toInt() ?? intervalSeconds : intervalSeconds,
    );
    notifyListeners();
    return null;
  }

  Future<void> stopRangeTest() async {
    await sendCommand('rangeTest', {'stop': true});
    final session = _rangeTest;
    if (session != null) {
      session.active = false;
      session.stopped = true;
      notifyListeners();
    }
  }

  /// Every phone paired with the node, this one included, has to enter the
  /// PIN again. Returns how many were removed, or null on failure.
  Future<int?> forgetPairedPhones() async {
    final response = await sendCommand('forgetPhones');
    if (response?['success'] != true) return null;
    final data = response?['data'];
    // This phone's own pairing is gone too, so forget it on our side as well
    final device = _connectedDevice?.bluetoothDevice;
    if (device != null && Platform.isAndroid) {
      unawaited(Future<void>.delayed(const Duration(seconds: 2), () async {
        try {
          await device.removeBond();
        } catch (_) {}
      }));
    }
    return data is Map ? (data['forgotten'] as num?)?.toInt() ?? 0 : 0;
  }

  /// Asks the node to restart. The connection drops right after.
  Future<bool> rebootNode() async {
    final response = await sendCommand('reboot');
    return response?['success'] == true;
  }

  Future<NetworkStats?> getNetworkStats() async {
    final response = await sendCommand('stats');
    final data = response?['data'];
    return data is Map<String, dynamic> ? NetworkStats.fromJson(data) : null;
  }

  // "Who hears me?"
  ProbeResult? _lastProbe;
  DateTime? _probeUntil;

  /// The last answers to "who hears me?", null before the first.
  ProbeResult? get lastProbe => _lastProbe;

  /// When the running question ends at the latest; null when none runs.
  DateTime? get probeUntil => _probeUntil;
  bool get probeRunning => _probeUntil != null && DateTime.now().isBefore(_probeUntil!);

  /// Called when the node learns its name is taken; the notification
  /// service listens here.
  void Function(String address)? onNameTaken;

  /// Asks the neighbours how well they hear the node. The answers arrive as
  /// a "probe" event within the returned time. Returns the node's error.
  Future<String?> startProbe() async {
    final response = await sendCommand('probe');
    if (response == null || response['success'] != true) {
      return response?['error']?.toString() ?? _lastError;
    }
    final data = response['data'];
    final seconds = data is Map ? ((data['seconds'] as num?)?.toInt() ?? 180) : 180;
    _probeUntil = DateTime.now().add(Duration(seconds: seconds + 5));
    notifyListeners();
    return null;
  }

  // Nodes reachable again after a lost route
  final RouteBackTracker _routeBack = RouteBackTracker();

  /// Called when the node says [peer] can be reached again and some
  /// messages to it failed.
  void Function(String peer)? onRouteBack;

  /// Hops to [peer] if it was reported reachable again in the last 30 minutes.
  int? reachableAgain(String peer) => _routeBack.hopsTo(peer);

  /// Failed direct messages to [peer] that can be sent again, oldest first.
  List<MeshMessage> failedTo(String peer) => RouteBackTracker.failedTo(_messages, peer);

  void dismissReachableAgain(String peer) {
    _routeBack.dismiss(peer);
    notifyListeners();
  }

  /// Sends every failed message to [peer] again, oldest first. Returns how
  /// many the node took; stops at the first refusal.
  Future<int> resendFailedTo(String peer) async {
    var sent = 0;
    for (final message in failedTo(peer)) {
      final result = await retryMessage(message);
      if (!result.ok) break;
      sent++;
    }
    _routeBack.dismiss(peer);
    notifyListeners();
    return sent;
  }

  // Priorities by message type (firmware 0.9.0)

  /// The node's priorities, or null when it is older than 0.9.0 or refused.
  Future<NodePriorities?> getPriorities() async {
    final response = await sendCommand('priorities');
    final data = response?['data'];
    if (response?['success'] == true && data is Map) {
      return NodePriorities.fromJson(Map<String, dynamic>.from(data));
    }
    if (response != null) _lastError = response['error']?.toString() ?? _lastError;
    return null;
  }

  /// Stores [changes] (any of public, channel, direct, announce, globalCap),
  /// or the defaults with [reset]. Returns the new values, or throws the
  /// node's error.
  Future<NodePriorities> applyPriorities(Map<String, dynamic> changes, {bool reset = false}) async {
    final response = await sendCommand('setPriorities', {...changes, if (reset) 'reset': true});
    final data = response?['data'];
    if (response?['success'] == true && data is Map) {
      return NodePriorities.fromJson(Map<String, dynamic>.from(data));
    }
    throw response?['error']?.toString() ?? _lastError;
  }

  // Bulletin board the node hosts (firmware 0.11.0)

  /// The board with all its posts (fetched a few at a time), or null when
  /// the node is older than 0.11.0 or refused.
  Future<BulletinBoard?> getBoard() async {
    BulletinBoard? board;
    for (var page = 0; page < 30; page++) {
      final response = await sendCommand('board', {'offset': board?.posts.length ?? 0});
      final data = response?['data'];
      if (response?['success'] != true || data is! Map) {
        if (response != null) _lastError = response['error']?.toString() ?? _lastError;
        return board;
      }
      final next = BulletinBoard.fromJson(Map<String, dynamic>.from(data));
      final before = board?.posts.length ?? 0;
      board = board == null ? next : board.withMore(next);
      if (board.complete || board.posts.length == before) break;
    }
    return board;
  }

  /// Applies [changes] (enabled, language, maxAgeDays, delete, clear) and
  /// returns the whole board again, or throws the node's error.
  Future<BulletinBoard> applyBoard(Map<String, dynamic> changes) async {
    final response = await sendCommand('setBoard', changes);
    if (response?['success'] != true) throw response?['error']?.toString() ?? _lastError;
    final board = await getBoard();
    if (board == null) throw _lastError;
    return board;
  }

  /// Whether a node we heard announces a bulletin board.
  bool hostsBoard(String address) => knownNodes.any((n) => n.address == address && n.hostsBoard);

  // Archive of the public channel the node keeps (firmware 0.12.0)

  /// One page of the archive (newest first), searched by [find] words or
  /// sender [from]; null when the node is older than 0.12.0 or refused.
  Future<MessageArchive?> getArchivePage({int offset = 0, String? find, String? from}) async {
    final response = await sendCommand('archive', {
      'offset': offset,
      if (find != null && find.trim().isNotEmpty) 'find': find.trim(),
      if (from != null && from.trim().isNotEmpty) 'from': from.trim(),
    });
    final data = response?['data'];
    if (response?['success'] == true && data is Map) {
      return MessageArchive.fromJson(Map<String, dynamic>.from(data));
    }
    if (response != null) _lastError = response['error']?.toString() ?? _lastError;
    return null;
  }

  /// Applies [changes] (enabled, scope, language, clear) and returns the
  /// first page again, or throws the node's error.
  Future<MessageArchive> applyArchive(Map<String, dynamic> changes) async {
    final response = await sendCommand('setArchive', changes);
    if (response?['success'] != true) throw response?['error']?.toString() ?? _lastError;
    final archive = await getArchivePage();
    if (archive == null) throw _lastError;
    return archive;
  }

  /// Whether a node we heard announces an archive.
  bool hostsArchive(String address) => knownNodes.any((n) => n.address == address && n.hostsArchive);

  // The node's clock (firmware 0.13.0)

  NodeTime? _nodeTime;

  /// The node's clock as last read, or null before the first answer.
  NodeTime? get nodeTime => _nodeTime;

  NodeTime? _readTime(Map<String, dynamic>? response) {
    final data = response?['data'];
    if (response?['success'] == true && data is Map) {
      _nodeTime = NodeTime.fromJson(Map<String, dynamic>.from(data));
      notifyListeners();
      return _nodeTime;
    }
    if (response != null) _lastError = response['error']?.toString() ?? _lastError;
    return null;
  }

  /// The node's time, or null when the node is older than 0.13.0.
  Future<NodeTime?> getNodeTime() async => _readTime(await sendCommand('time'));

  /// Sets the node's time and offset from this phone ([now] for tests).
  Future<NodeTime?> setNodeTimeFromPhone({DateTime? now}) async =>
      _readTime(await sendCommand('setTime', NodeTime.setTimeArgs(now ?? DateTime.now())));

  // Backbone filter (firmware 0.10.0)

  /// The backbone filter, or null when the node is older than 0.10.0 or refused.
  Future<BackboneFilter?> getFilter() async {
    final response = await sendCommand('filter');
    final data = response?['data'];
    if (response?['success'] == true && data is Map) {
      return BackboneFilter.fromJson(Map<String, dynamic>.from(data));
    }
    if (response != null) _lastError = response['error']?.toString() ?? _lastError;
    return null;
  }

  /// Applies [changes] (public, channels, traces, announces as bools, block
  /// or unblock as a pattern), or removes everything with [clear]. Returns
  /// the new filter, or throws the node's error.
  Future<BackboneFilter> applyFilter(Map<String, dynamic> changes, {bool clear = false}) async {
    final params = {...changes, if (clear) 'clear': true};
    for (final key in const ['block', 'unblock']) {
      if (params[key] is String) params[key] = BackboneFilter.clean(params[key] as String);
    }
    final response = await sendCommand('setFilter', params);
    final data = response?['data'];
    if (response?['success'] == true && data is Map) {
      return BackboneFilter.fromJson(Map<String, dynamic>.from(data));
    }
    throw response?['error']?.toString() ?? _lastError;
  }

  // Static routes on the node
  List<StaticRoute> _staticRoutes = [];
  int _staticRouted = 0;
  List<StaticRoute> get staticRoutes => List.unmodifiable(_staticRoutes);

  /// Messages the node sent along a static route since it started.
  int get staticRouted => _staticRouted;

  Future<String?> refreshStaticRoutes() => _routesCommand('routes', const {});
  Future<String?> setStaticRoute(String pattern, String via) =>
      _routesCommand('setRoute', {'pattern': StaticRoute.clean(pattern), 'via': StaticRoute.clean(via)});
  Future<String?> removeStaticRoute(String pattern) => _routesCommand('removeRoute', {'pattern': pattern});

  Future<String?> _routesCommand(String command, Map<String, dynamic> params) async {
    final response = await sendCommand(command, params);
    if (response == null || response['success'] != true) {
      final error = response?['error']?.toString() ?? _lastError;
      notifyListeners();
      return error;
    }
    final data = response['data'];
    _staticRoutes = StaticRoute.listFromJson(data);
    _staticRouted = data is Map ? ((data['used'] as num?)?.toInt() ?? 0) : 0;
    notifyListeners();
    return null;
  }

  // Nodes whose messages the connected node hides
  List<String> _blocked = [];
  int _blockedHidden = 0;
  List<String> get blocked => List.unmodifiable(_blocked);
  int get blockedHidden => _blockedHidden;
  bool isBlocked(String address) => _blocked.contains(address.trim().toLowerCase());

  Future<List<String>?> refreshBlocked() => _blockListCommand('blocked', const {});
  Future<List<String>?> blockNode(String address) =>
      _blockListCommand('block', {'address': address.trim().toLowerCase()});
  Future<List<String>?> unblockNode(String address) => _blockListCommand('unblock', {'address': address});

  Future<List<String>?> _blockListCommand(String command, Map<String, dynamic> params) async {
    final response = await sendCommand(command, params);
    if (response == null || response['success'] != true) {
      if (response != null) _lastError = response['error']?.toString() ?? _lastError;
      notifyListeners();
      return null;
    }
    final data = response['data'];
    final list = data is Map ? data['blocked'] : null;
    _blocked = list is List ? list.map((e) => e.toString()).toList() : [];
    _blockedHidden = data is Map ? ((data['hidden'] as num?)?.toInt() ?? 0) : 0;
    notifyListeners();
    return _blocked;
  }

  @override
  void dispose() {
    stopScan();
    disconnect();
    super.dispose();
  }
}