/// MQTT bridge settings as the node reports them. Passwords never come back;
/// the node only says whether one is stored.
class MqttSettings {
  final bool enabled;
  final String ssid;
  final bool wifiPassSet;
  final String host;
  final int port;
  final String user;
  final bool passSet;
  final String prefix;

  /// off, wifi (joining Wi-Fi), broker (reaching the server), online
  final String state;

  /// Where the node publishes, for example realmesh/ana_beograd
  final String topic;

  const MqttSettings({
    this.enabled = false,
    this.ssid = '',
    this.wifiPassSet = false,
    this.host = '',
    this.port = 1883,
    this.user = '',
    this.passSet = false,
    this.prefix = 'realmesh',
    this.state = 'off',
    this.topic = '',
  });

  factory MqttSettings.fromJson(Map<String, dynamic> json) {
    int port = 1883;
    final p = json['port'];
    if (p is int && p > 0 && p < 65536) port = p;
    return MqttSettings(
      enabled: json['enabled'] == true,
      ssid: json['ssid']?.toString() ?? '',
      wifiPassSet: json['wifiPassSet'] == true,
      host: json['host']?.toString() ?? '',
      port: port,
      user: json['user']?.toString() ?? '',
      passSet: json['passSet'] == true,
      prefix: (json['prefix']?.toString() ?? '').isEmpty ? 'realmesh' : json['prefix'].toString(),
      state: json['state']?.toString() ?? 'off',
      topic: json['topic']?.toString() ?? '',
    );
  }

  bool get online => state == 'online';

  /// Same rule as the firmware: 1-32 characters, no # + / or spaces.
  static bool validPrefix(String prefix) =>
      prefix.isNotEmpty && prefix.length <= 32 && !RegExp(r'[#+/ ]').hasMatch(prefix);

  /// The changes to send. A password field left empty keeps the stored one.
  static Map<String, dynamic> changes({
    required bool enabled,
    required String ssid,
    required String wifiPass,
    required String host,
    required int port,
    required String user,
    required String pass,
    required String prefix,
  }) {
    final out = <String, dynamic>{
      'enabled': enabled,
      'ssid': ssid.trim(),
      'host': host.trim(),
      'port': port,
      'user': user.trim(),
      'prefix': prefix.trim(),
    };
    if (wifiPass.isNotEmpty) out['wifiPass'] = wifiPass;
    if (pass.isNotEmpty) out['pass'] = pass;
    return out;
  }
}
