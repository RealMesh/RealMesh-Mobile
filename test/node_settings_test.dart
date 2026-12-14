import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/node_settings.dart';

void main() {
  test('settings answer from the node is read', () {
    final s = NodeSettings.fromJson({
      'name': 'pera',
      'subdomain': 'bg',
      'stationary': true,
      'txPower': 14,
      'txPowerMin': 2,
      'txPowerMax': 22,
      'radioProfile': 'fast',
      'activeRadioProfile': 'long',
      'profiles': ['long', 'medium', 'fast'],
    });
    expect(s.name, 'pera');
    expect(s.stationary, isTrue);
    expect(s.txPower, 14);
    expect(s.restartNeeded, isTrue);
    expect(s.copyWith(radioProfile: 'long').restartNeeded, isFalse);
  });

  test('missing fields fall back to defaults', () {
    final s = NodeSettings.fromJson({});
    expect(s.radioProfile, 'long');
    expect(s.profiles, ['long', 'medium', 'fast']);
    expect(s.restartNeeded, isFalse);
  });
}
