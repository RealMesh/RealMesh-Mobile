/// Answer to the "status" command of the connected node.
///
/// Parsed by hand so that older and newer firmware both work: unknown
/// fields are ignored and missing ones stay null.
class NodeStatus {
  final String address;
  final int state;
  final int uptime;
  final bool stationary;

  /// The node heard a backbone node recently (null: firmware too old)
  final bool? backboneNearby;

  final int? knownNodes;
  final int? batteryPercentage;

  /// Cell voltage in millivolts; null when unknown.
  final int? batteryMv;

  /// False when the node runs from USB without a cell; null on old firmware.
  final bool? batteryPresent;

  /// 'ok', 'low' or 'critical'.
  final String? batteryLevel;
  final int? messagesSent;
  final int? messagesReceived;
  final int? errors;

  final double? radioFrequency;
  final double? radioBandwidth;
  final int? radioSf;
  final int? radioTxPower;

  final String? firmwareVersion;
  final int? protocolVersion;

  /// Longest text the node accepts for the public channel.
  final int? maxPublicLength;

  /// Messages waiting in the node's radio queue.
  final int? txQueue;

  /// Another node holds this node's name (firmware 0.7.0); null when not.
  final NameTaken? nameTaken;

  /// A "who hears me?" question is running.
  final bool probeRunning;

  const NodeStatus({
    required this.address,
    required this.state,
    required this.uptime,
    required this.stationary,
    this.backboneNearby,
    this.knownNodes,
    this.batteryPercentage,
    this.batteryMv,
    this.batteryPresent,
    this.batteryLevel,
    this.messagesSent,
    this.messagesReceived,
    this.errors,
    this.radioFrequency,
    this.radioBandwidth,
    this.radioSf,
    this.radioTxPower,
    this.firmwareVersion,
    this.protocolVersion,
    this.maxPublicLength,
    this.txQueue,
    this.nameTaken,
    this.probeRunning = false,
  });

  factory NodeStatus.fromJson(Map<String, dynamic> json) {
    int? i(List<String> keys) {
      for (final k in keys) {
        final v = json[k];
        if (v is num) return v.toInt();
      }
      return null;
    }

    double? d(String key) => (json[key] as num?)?.toDouble();
    final battery = json['battery'] is Map ? Map<String, dynamic>.from(json['battery'] as Map) : null;

    return NodeStatus(
      address: json['address']?.toString() ?? '',
      state: i(['state']) ?? 0,
      uptime: i(['uptime']) ?? 0,
      stationary: json['stationary'] == true || json['role'] == 'backbone',
      backboneNearby: json['backboneNearby'] is bool ? json['backboneNearby'] as bool : null,
      knownNodes: i(['knownNodes', 'known_nodes']),
      batteryPercentage: (battery?['percent'] as num?)?.toInt() ?? i(['batteryPercent', 'battery_percent']),
      batteryMv: (battery?['mv'] as num?)?.toInt(),
      batteryPresent: battery?['present'] is bool ? battery!['present'] as bool : null,
      batteryLevel: battery?['level']?.toString(),
      messagesSent: i(['messagesSent', 'messages_sent']),
      messagesReceived: i(['messagesReceived', 'messages_received']),
      errors: i(['errors']),
      radioFrequency: d('frequency'),
      radioBandwidth: d('bandwidth'),
      radioSf: i(['spreadingFactor', 'sf']),
      radioTxPower: i(['txPower', 'tx_power']),
      firmwareVersion: json['firmware']?.toString(),
      protocolVersion: i(['protocol']),
      maxPublicLength: i(['maxPublicLength']),
      txQueue: i(['txQueue']),
      nameTaken: json['nameTaken'] is Map ? NameTaken.fromJson(Map<String, dynamic>.from(json['nameTaken'] as Map)) : null,
      probeRunning: json['probeRunning'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'address': address,
        'state': state,
        'uptime': uptime,
        'stationary': stationary,
        if (knownNodes != null) 'knownNodes': knownNodes,
        if (firmwareVersion != null) 'firmware': firmwareVersion,
        if (protocolVersion != null) 'protocol': protocolVersion,
        if (radioFrequency != null) 'frequency': radioFrequency,
      };

  String get domain {
    final parts = address.split('@');
    return parts.length > 1 ? parts[1] : 'unknown';
  }

  String get nodeType => stationary ? 'Backbone' : 'Client';

  int get uptimeSeconds => uptime;

  String get stateDescription {
    switch (state) {
      case 0: return 'Initializing';
      case 1: return 'Name Conflict';
      case 2: return 'Discovering';
      case 3: return 'Operational';
      case 4: return 'Error';
      default: return 'Unknown';
    }
  }

  String get formattedUptime {
    final duration = Duration(seconds: uptime);
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;

    if (days > 0) {
      return '${days}d ${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  bool get batteryLow => batteryPresent != false && (batteryLevel == 'low' || batteryLevel == 'critical');

  @override
  String toString() {
    return 'NodeStatus{address: $address, state: $state, uptime: $uptime, stationary: $stationary}';
  }
}

/// Why the node's name can't be used: another node holds it.
class NameTaken {
  /// The other node's UUID.
  final String holder;

  /// When the holder was last heard, in minutes.
  final int heardMinutesAgo;

  /// Who told us (the holder itself or a backbone node).
  final String toldBy;

  const NameTaken({required this.holder, required this.heardMinutesAgo, required this.toldBy});

  factory NameTaken.fromJson(Map<String, dynamic> json) => NameTaken(
        holder: json['holder']?.toString() ?? '',
        heardMinutesAgo: (json['heardMinutesAgo'] as num?)?.toInt() ?? 0,
        toldBy: json['toldBy']?.toString() ?? '',
      );

  /// The holder keeps the name until it is silent this long (72 h).
  static const holdMinutes = 72 * 60;

  /// Roughly when the name frees up if the holder stays silent, in hours.
  int get freeInHours {
    final left = holdMinutes - heardMinutesAgo;
    return left <= 0 ? 0 : (left + 59) ~/ 60;
  }
}
