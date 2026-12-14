/// A private channel the connected node belongs to: a group chat that only
/// nodes holding its key can read.
class PrivateChannel {
  final String name;

  /// 22 characters of URL-safe base64 (16 bytes)
  final String key;

  const PrivateChannel({required this.name, required this.key});

  /// Address used to send to it and in message history
  String get address => '#$name';

  /// 2-16 lowercase letters, digits, _ or -
  static bool isValidName(String name) => RegExp(r'^[a-z0-9_-]{2,16}$').hasMatch(name);

  /// 22 URL-safe base64 characters (padding and standard base64 accepted)
  static bool isValidKey(String key) =>
      RegExp(r'^[A-Za-z0-9_\-+/]{22}(==)?$').hasMatch(key.trim());

  static List<PrivateChannel> listFromJson(Map<String, dynamic> json) {
    final list = json['channels'];
    if (list is! List) return const [];
    return [
      for (final c in list)
        if (c is Map && c['name'] != null)
          PrivateChannel(name: c['name'].toString(), key: c['key']?.toString() ?? ''),
    ];
  }
}
