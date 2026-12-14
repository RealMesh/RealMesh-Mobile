import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/known_node.dart';
import '../models/mesh_message.dart';
import '../models/realmesh_device.dart';
import '../models/node_status.dart';

class BluetoothProvider extends ChangeNotifier {
  static const String serviceUuid = '12345678-1234-1234-1234-123456789abc';
  static const String characteristicUuid = '87654321-4321-4321-4321-cba987654321';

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

  // Getters
  bool get isScanning => _isScanning;
  bool get isBluetoothEnabled => _isBluetoothEnabled;
  List<RealMeshDevice> get devices => List.unmodifiable(_devices);
  RealMeshDevice? get connectedDevice => _connectedDevice;
  NodeStatus? get nodeStatus => _nodeStatus;
  String get lastError => _lastError;
  bool get isConnected => _connectedDevice != null && _characteristic != null;

  List<MeshMessage> get messages => List.unmodifiable(_messages);
  List<MeshMessage> get publicMessages =>
      _messages.where((m) => m.isPublic).toList(growable: false);
  List<KnownNode> get knownNodes => List.unmodifiable(_knownNodes);

  /// Direct messages exchanged with one address, oldest first.
  List<MeshMessage> conversationWith(String address) =>
      _messages.where((m) => !m.isPublic && m.peer == address).toList(growable: false);

  /// Addresses with a direct conversation, most recent first.
  List<String> get conversationPartners {
    final seen = <String>{};
    final result = <String>[];
    for (final m in _messages.reversed) {
      if (!m.isPublic && seen.add(m.peer)) result.add(m.peer);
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

      // Discover services
      List<BluetoothService> services = await device.bluetoothDevice.discoverServices();

      // Find our service and characteristic
      for (BluetoothService service in services) {
        if (service.uuid.toString().toLowerCase() == serviceUuid.toLowerCase()) {
          for (BluetoothCharacteristic characteristic in service.characteristics) {
            if (characteristic.uuid.toString().toLowerCase() == characteristicUuid.toLowerCase()) {
              _characteristic = characteristic;

              // Answers and notifications from the node arrive here.
              // onValueReceived only reports what the node sent, not our
              // own writes.
              if (characteristic.properties.notify) {
                await characteristic.setNotifyValue(true);
                _valueSubscription = characteristic.onValueReceived.listen((value) {
                  if (value.isNotEmpty) {
                    _handleCharacteristicData(utf8.decode(value, allowMalformed: true));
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

              // Get initial status and the nodes the node already knows
              await getNodeStatus();
              await refreshKnownNodes();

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
    switch (json['type']) {
      case 'message':
        _onMessageNotification(json);
        return;
      case 'delivery':
        _onDeliveryNotification(json);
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

  void _onMessageNotification(Map<String, dynamic> json) {
    final message = MeshMessage.fromNotification(json, _nodeStatus?.address ?? '');

    // The node shows each message once, but an app reconnect or a repeated
    // notification must not list it twice.
    final duplicate = _messages.any((m) =>
        !m.isOutgoing && m.id == message.id && m.id != 0 && m.from == message.from);
    if (duplicate) return;

    _messages.add(message);
    _trimAndSaveMessages();
    notifyListeners();
  }

  void _onDeliveryNotification(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt();
    if (id == null) return;
    final delivered = json['status'] == 'delivered';

    for (final m in _messages.reversed) {
      if (m.isOutgoing && m.id == id) {
        m.status = delivered ? MessageStatus.delivered : MessageStatus.failed;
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

  /// Sends a message to an address, or to the public channel with "svet".
  ///
  /// The node only queues it; for direct messages a delivery notification
  /// later turns the message's status into delivered or failed.
  Future<SendResult> sendMessage(String targetAddress, String message) async {
    final response = await sendCommand('send', {
      'address': targetAddress,
      'message': message,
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

    _messages.add(MeshMessage(
      id: id,
      from: _nodeStatus?.address ?? '',
      to: isPublic ? 'svet' : targetAddress,
      text: message,
      isPublic: isPublic,
      isOutgoing: true,
      timestamp: DateTime.now(),
      status: isPublic ? MessageStatus.broadcast : MessageStatus.queued,
    ));
    _trimAndSaveMessages();
    notifyListeners();
    return SendResult.ok(id);
  }

  Future<Map<String, dynamic>?> getNetworkStats() async {
    final response = await sendCommand('stats');
    final data = response?['data'];
    return data is Map<String, dynamic> ? data : null;
  }

  @override
  void dispose() {
    stopScan();
    disconnect();
    super.dispose();
  }
}