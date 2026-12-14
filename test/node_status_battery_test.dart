import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/node_status.dart';

void main() {
  test('battery block of the status is read', () {
    final s = NodeStatus.fromJson({
      'address': 'pera@bg',
      'battery': {'present': true, 'percent': 15, 'mv': 3650, 'level': 'low'},
    });
    expect(s.batteryPercentage, 15);
    expect(s.batteryMv, 3650);
    expect(s.batteryLow, isTrue);
  });

  test('USB power without a cell is no warning', () {
    final s = NodeStatus.fromJson({'battery': {'present': false}});
    expect(s.batteryPresent, isFalse);
    expect(s.batteryLow, isFalse);
  });

  test('older firmware with only batteryPercent still works', () {
    final s = NodeStatus.fromJson({'batteryPercent': 80});
    expect(s.batteryPercentage, 80);
    expect(s.batteryPresent, isNull);
    expect(s.batteryLow, isFalse);
  });
}
