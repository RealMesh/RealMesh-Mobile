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

  test('pairing PIN', () {
    final s = NodeSettings.fromJson({'blePin': 123456, 'pairedPhones': 2});
    expect(s.blePinText, '123456');
    expect(s.pairedPhones, 2);
    expect(NodeSettings.fromJson({}).blePin, 0);
    expect(NodeSettings.isValidPin('123456'), isTrue);
    expect(NodeSettings.isValidPin('012345'), isFalse);
    expect(NodeSettings.isValidPin('12345'), isFalse);
    expect(NodeSettings.isValidPin('12a456'), isFalse);
  });
}
