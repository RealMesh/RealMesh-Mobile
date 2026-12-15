/// One message in the app's history: sent from this phone or received
/// by the connected node and pushed to the app as a "message" notification.
enum MessageStatus {
  /// Accepted by the node and waiting in its radio queue.
  queued,

  /// A neighbouring node was heard passing it on toward the destination.
  relayed,

  /// The destination acknowledged it (direct messages only).
  delivered,

  /// No acknowledgement after all retries.
  failed,

  /// Public message handed to the radio; public messages have no receipt.
  broadcast,

  /// Received from the mesh.
  received,
}

class MeshMessage {
  /// Message ID assigned by the sending node (0 if unknown).
  final int id;
  final String from;

  /// Destination address, or "svet" for the public channel.
  final String to;
  final String text;
  final bool isPublic;
  final bool isOutgoing;
  final bool isEmergency;

  /// Sent or received end-to-end encrypted (direct messages only).
  final bool isEncrypted;

  /// Private channel name (without #), null for svet and direct messages
  final String? channel;
  final DateTime timestamp;
  MessageStatus status;

  // Radio details of received messages.
  final int? hops;
  final int? rssi;
  final double? snr;

  /// Set for a public message the node missed and got later from a
  /// backbone node: roughly how many minutes before it arrived it was sent.
  final int? lateMinutes;

  /// Sent or received as an important direct message, which the mesh
  /// sends ahead of ordinary traffic (firmware 0.8.0 and later).
  final bool isImportant;

  MeshMessage({
    required this.id,
    required this.from,
    required this.to,
    required this.text,
    required this.isPublic,
    required this.isOutgoing,
    required this.timestamp,
    required this.status,
    this.isEmergency = false,
    this.isEncrypted = false,
    this.channel,
    this.hops,
    this.rssi,
    this.snr,
    this.lateMinutes,
    this.isImportant = false,
  });

  /// Got later from a backbone node instead of live
  bool get isMissedEarlier => lateMinutes != null;

  /// The other side of a direct conversation.
  String get peer => isOutgoing ? to : from;

  /// Builds a message from a firmware "message" notification.
  factory MeshMessage.fromNotification(Map<String, dynamic> json, String ownAddress,
      {DateTime? receivedAt}) {
    final channel = json['channel']?.toString() ?? 'direct';
    final private = channel.startsWith('#') ? channel.substring(1) : null;
    final late = json['history'] == true ? (_asInt(json['ageMin']) ?? 0) : null;
    final arrived = receivedAt ?? DateTime.now();
    return MeshMessage(
      id: _asInt(json['id']) ?? 0,
      from: json['from']?.toString() ?? '?',
      to: channel == 'svet' ? 'svet' : (private != null ? channel : ownAddress),
      channel: private,
      text: json['message']?.toString() ?? '',
      isPublic: channel == 'svet',
      isOutgoing: false,
      isEmergency: json['emergency'] == true,
      isEncrypted: json['encrypted'] == true,
      // A missed one is shown at about the time it was sent
      timestamp: late == null ? arrived : arrived.subtract(Duration(minutes: late)),
      status: MessageStatus.received,
      hops: late == null ? _asInt(json['hops']) : null,
      rssi: _asInt(json['rssi']),
      snr: (json['snr'] as num?)?.toDouble(),
      lateMinutes: late,
      isImportant: json['emergency'] != true &&
          (json['important'] == true || (_asInt(json['priority']) ?? 0) >= importantPriority),
    );
  }

  /// Lowest priority the firmware calls important.
  static const int importantPriority = 200;

  Map<String, dynamic> toJson() => {
        'id': id,
        'from': from,
        'to': to,
        'text': text,
        'public': isPublic,
        'out': isOutgoing,
        'emergency': isEmergency,
        if (isEncrypted) 'enc': true,
        if (channel != null) 'ch': channel,
        'ts': timestamp.millisecondsSinceEpoch,
        'status': status.name,
        if (hops != null) 'hops': hops,
        if (rssi != null) 'rssi': rssi,
        if (snr != null) 'snr': snr,
        if (lateMinutes != null) 'late': lateMinutes,
        if (isImportant) 'imp': true,
      };

  factory MeshMessage.fromJson(Map<String, dynamic> json) {
    var status = MessageStatus.values.firstWhere(
      (s) => s.name == json['status'],
      orElse: () => MessageStatus.received,
    );
    // A message still queued when the app closed has an unknown outcome;
    // the node may have reported it while the app was away.
    if (status == MessageStatus.queued || status == MessageStatus.relayed) {
      status = MessageStatus.failed;
    }
    return MeshMessage(
      id: _asInt(json['id']) ?? 0,
      from: json['from']?.toString() ?? '?',
      to: json['to']?.toString() ?? '?',
      text: json['text']?.toString() ?? '',
      isPublic: json['public'] == true,
      isOutgoing: json['out'] == true,
      isEmergency: json['emergency'] == true,
      isEncrypted: json['enc'] == true,
      channel: json['ch']?.toString(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(_asInt(json['ts']) ?? 0),
      status: status,
      hops: _asInt(json['hops']),
      rssi: _asInt(json['rssi']),
      snr: (json['snr'] as num?)?.toDouble(),
      lateMinutes: _asInt(json['late']),
      isImportant: json['imp'] == true,
    );
  }

  /// The status after a "delivery" notification from the node, whose
  /// status is "relayed", "delivered" or "failed". "Relayed" is only an
  /// in-between step and never replaces a final answer.
  static MessageStatus afterDeliveryReport(MessageStatus current, String? report) {
    switch (report) {
      case 'relayed':
        return current == MessageStatus.queued ? MessageStatus.relayed : current;
      case 'delivered':
        return MessageStatus.delivered;
      default:
        return MessageStatus.failed;
    }
  }

  /// A direct message of this phone's that can be sent again.
  bool get canRetry => isOutgoing && !isPublic && channel == null && status == MessageStatus.failed;

  /// Part of a one-to-one conversation (not svet, not a private channel)
  bool get isDirect => !isPublic && channel == null;

  static int? _asInt(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
}

/// Result of asking the node to send a message.
class SendResult {
  final bool ok;
  final int id;
  final String? error;

  /// The message is encrypted and the node first asks the other node for
  /// its key, so delivery takes a little longer.
  final bool waitingForKey;

  const SendResult.ok(this.id, {this.waitingForKey = false})
      : ok = true,
        error = null;
  const SendResult.failed(this.error)
      : ok = false,
        id = 0,
        waitingForKey = false;
}

/// Answer of the node's "security" command for one other node.
class SecurityInfo {
  final String address;
  final bool haveKey;

  /// Security code to compare in person, e.g. "1234 5678 9012"; empty
  /// until the key is known.
  final String code;
  final String ownFingerprint;

  const SecurityInfo({required this.address, required this.haveKey, required this.code,
      required this.ownFingerprint});

  factory SecurityInfo.fromJson(Map<String, dynamic> json) => SecurityInfo(
        address: json['address']?.toString() ?? '',
        haveKey: json['haveKey'] == true,
        code: json['code']?.toString() ?? '',
        ownFingerprint: json['ownFingerprint']?.toString() ?? '',
      );
}

/// What happened to an SOS sent from the app.
class SosResult {
  final bool ok;
  final bool withPosition;
  final String? error;

  const SosResult({required this.ok, required this.withPosition, this.error});
}

/// Finds "lat,lon" in an SOS text, e.g. "Pozicija 44.81234,20.45678".
({double lat, double lon})? positionInText(String text) {
  final match = RegExp(r'(-?\d{1,2}\.\d{3,}),\s*(-?\d{1,3}\.\d{3,})').firstMatch(text);
  if (match == null) return null;
  final lat = double.tryParse(match.group(1)!);
  final lon = double.tryParse(match.group(2)!);
  if (lat == null || lon == null || lat.abs() > 90 || lon.abs() > 180) return null;
  return (lat: lat, lon: lon);
}
