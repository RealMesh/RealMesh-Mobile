import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/node_settings.dart';

void main() {
  test('region and its limits come from the node', () {
    final s = NodeSettings.fromJson({
      'name': 'ana', 'subdomain': 'bg', 'txPower': 20,
      'region': 'EU_868', 'activeRegion': 'EU_868',
      'regions': ['EU_868', 'US_915'], 'regionMaxTxPower': 22, 'dutyPercent': 9,
    });
    expect(s.regions, ['EU_868', 'US_915']);
    expect(s.dutyPercent, 9);
    expect(s.restartNeeded, isFalse);
    expect(s.copyWith(region: 'US_915').restartNeeded, isTrue);
  });

  test('older firmware has no region choice', () {
    final s = NodeSettings.fromJson({'name': 'ana', 'subdomain': 'bg'});
    expect(s.regions, isEmpty);
    expect(s.restartNeeded, isFalse);
  });
}
