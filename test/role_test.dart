import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/node_settings.dart';
import 'package:realmesh_mobile/models/node_status.dart';

void main() {
  test('role and nearby backbone from the node status', () {
    final status = NodeStatus.fromJson({'address': 'mika@zemun', 'role': 'client', 'backboneNearby': true});
    expect(status.stationary, isFalse);
    expect(status.backboneNearby, isTrue);
    expect(status.nodeType, 'Client');
    final backbone = NodeStatus.fromJson({'address': 'kula@zemun', 'stationary': true});
    expect(backbone.stationary, isTrue);
    expect(backbone.backboneNearby, isNull);
  });

  test('power saving only on client nodes', () {
    final settings = NodeSettings.fromJson({
      'name': 'mika', 'subdomain': 'zemun', 'stationary': false, 'txPower': 20,
      'radioProfile': 'long', 'activeRadioProfile': 'long', 'powerSave': true, 'powerSaveActive': true,
    });
    expect(settings.powerSave, isTrue);
    expect(settings.copyWith(stationary: true).powerSaveActive, isFalse);
    expect(settings.copyWith(powerSave: false).powerSaveActive, isFalse);
  });
}
