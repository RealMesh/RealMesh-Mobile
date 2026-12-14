/// The answer to a remote admin command (see the firmware's RealMeshAdmin.h).
class AdminAnswer {
  /// Why the command did not go out or got no answer; null when it did.
  final String? error;

  /// What the other node answered, e.g. {"c":"status","v":"0.5.0",...}
  final Map<String, dynamic> reply;

  const AdminAnswer({this.error, this.reply = const {}});

  /// The other node refused or could not do it ("not allowed", "bad value"...)
  String? get refused => reply['err']?.toString();

  bool get ok => error == null && refused == null;

  /// Builds the answer from an "adminReply" event of the node.
  factory AdminAnswer.fromEvent(Map<String, dynamic> json) {
    final reply = json['reply'];
    if (reply is Map) return AdminAnswer(reply: Map<String, dynamic>.from(reply));
    return AdminAnswer(reply: {'err': json['text']?.toString() ?? 'no answer'});
  }

  /// The values to show, in a fixed order, without the command name.
  List<MapEntry<String, String>> get fields {
    const order = [
      'v', 'role', 'region', 'tx', 'power', 'encrypt', 'bat', 'mv', 'up', //
      'nf', 'rssi', 'airS', 'duty', 'rx', 'rxErr', 'busy', 'sent', 'sendErr', 'fwd', 'skip', 'again', 'dup', //
      'nodes', 'queue', 'held', 'key', 'reboot',
    ];
    final keys = [...order.where(reply.containsKey), ...reply.keys.where((k) => !order.contains(k) && k != 'c' && k != 'ok' && k != 'err')];
    return [for (final k in keys) MapEntry(k, _format(k, reply[k]))];
  }

  static String _format(String key, dynamic value) {
    switch (key) {
      case 'up':
        final s = (value as num?)?.toInt() ?? 0;
        if (s < 3600) return '${s ~/ 60} min';
        if (s < 86400) return '${s ~/ 3600} h ${(s % 3600) ~/ 60} min';
        return '${s ~/ 86400} d ${(s % 86400) ~/ 3600} h';
      case 'tx':
      case 'nf':
      case 'rssi':
        return '$value dBm';
      case 'airS':
        return '$value s';
      case 'bat':
      case 'duty':
        return '$value%';
      case 'mv':
        return '${((value as num?) ?? 0) / 1000} V';
      default:
        return '$value';
    }
  }
}
