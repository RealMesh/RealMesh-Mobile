import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/range_test.dart';

void main() {
  test('probe and summary from the node', () {
    final p = RangeProbe.fromJson({
      'success': true,
      'hops': 2,
      'rssiThere': -101,
      'snrThere': -4.5,
      'rssiBack': -99,
      'snrBack': -3.25,
    }, at: DateTime.utc(2026, 12, 14, 12));
    expect(p.success, isTrue);
    expect(p.hops, 2);
    expect(p.rssiBack, -99);
    final s = RangeTestSummary.fromJson({'sent': 4, 'answered': 3, 'count': 10, 'lossPercent': 25, 'avgRssi': -100});
    expect(s.lossPercent, 25);
    expect(s.avgSnr, isNull);
  });

  test('csv lists every probe', () {
    final session = RangeTestSession(target: 'deki@zemun', count: 2, intervalSeconds: 30);
    session.probes.add(RangeProbe.fromJson({'success': true, 'hops': 1, 'rssiBack': -90, 'snrBack': 5},
        at: DateTime.utc(2026, 12, 14, 12)).withPosition(44.8, 20.4));
    session.probes.add(RangeProbe(at: DateTime.utc(2026, 12, 14, 12, 0, 30), success: false));
    final lines = session.toCsv().trim().split('\n');
    expect(lines.length, 3);
    expect(lines[1], contains('deki@zemun,1,1,'));
    expect(lines[1], endsWith('44.800000,20.400000'));
    expect(lines[2], contains(',0,,'));
  });
}
