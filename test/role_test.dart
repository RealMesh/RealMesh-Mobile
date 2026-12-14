import 'package:flutter_test/flutter_test.dart';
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
}
