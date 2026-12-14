import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/mqtt_settings.dart';

void main() {
  test('reads what the node reports', () {
    final s = MqttSettings.fromJson({
      'enabled': true,
      'ssid': 'Kuca',
      'wifiPassSet': true,
      'host': '192.168.1.10',
      'port': 1884,
      'user': 'ha',
      'passSet': false,
      'prefix': 'mesh',
      'state': 'online',
      'topic': 'mesh/ana_beograd',
    });
    expect(s.enabled, isTrue);
    expect(s.port, 1884);
    expect(s.wifiPassSet, isTrue);
    expect(s.online, isTrue);
    expect(s.topic, 'mesh/ana_beograd');
  });

  test('falls back to defaults', () {
    final s = MqttSettings.fromJson({'port': 99999, 'prefix': ''});
    expect(s.port, 1883);
    expect(s.prefix, 'realmesh');
    expect(s.state, 'off');
    expect(s.online, isFalse);
  });

  test('prefix follows the firmware rule', () {
    expect(MqttSettings.validPrefix('realmesh'), isTrue);
    expect(MqttSettings.validPrefix(''), isFalse);
    expect(MqttSettings.validPrefix('a/b'), isFalse);
    expect(MqttSettings.validPrefix('a b'), isFalse);
    expect(MqttSettings.validPrefix('#'), isFalse);
    expect(MqttSettings.validPrefix('x' * 33), isFalse);
  });

  test('empty passwords are not sent, so the stored ones stay', () {
    final c = MqttSettings.changes(
      enabled: true,
      ssid: ' Kuca ',
      wifiPass: '',
      host: 'ha.local',
      port: 1883,
      user: '',
      pass: 'tajna',
      prefix: 'realmesh',
    );
    expect(c.containsKey('wifiPass'), isFalse);
    expect(c['pass'], 'tajna');
    expect(c['ssid'], 'Kuca');
  });
}
