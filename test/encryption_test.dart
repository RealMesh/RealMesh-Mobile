import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/mesh_message.dart';
import 'package:realmesh_mobile/models/node_settings.dart';

void main() {
  test('encrypted flag comes from the node and survives saving', () {
    final message = MeshMessage.fromNotification(
        {'id': 7, 'from': 'deki@zemun', 'message': 'zdravo', 'channel': 'direct', 'encrypted': true},
        'mika@zemun');
    expect(message.isEncrypted, isTrue);
    final saved = MeshMessage.fromJson(message.toJson());
    expect(saved.isEncrypted, isTrue);
    final plain = MeshMessage.fromJson(MeshMessage.fromNotification(
        {'id': 8, 'from': 'deki@zemun', 'message': 'x', 'channel': 'svet'}, 'mika@zemun').toJson());
    expect(plain.isEncrypted, isFalse);
  });

  test('security info parses the node answer', () {
    final info = SecurityInfo.fromJson(
        {'address': 'deki@zemun', 'haveKey': true, 'code': '1234 5678 9012', 'ownFingerprint': '4F2A 91C0 7B3E'});
    expect(info.haveKey, isTrue);
    expect(info.code, '1234 5678 9012');
    expect(SecurityInfo.fromJson({'address': 'a@b'}).haveKey, isFalse);
  });

  test('settings carry the encryption switch only from new firmware', () {
    final base = {
      'name': 'mika', 'subdomain': 'zemun', 'stationary': false, 'txPower': 20,
      'radioProfile': 'long', 'activeRadioProfile': 'long',
    };
    expect(NodeSettings.fromJson(base).encryptDirect, isNull);
    final settings = NodeSettings.fromJson({...base, 'encryptDirect': true, 'keyFingerprint': 'AB', 'knownKeys': 3});
    expect(settings.encryptDirect, isTrue);
    expect(settings.knownKeys, 3);
    expect(settings.copyWith(encryptDirect: false).encryptDirect, isFalse);
    expect(settings.copyWith(txPower: 10).keyFingerprint, 'AB');
  });
}
