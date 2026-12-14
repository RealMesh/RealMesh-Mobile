import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/trace_result.dart';

void main() {
  test('trace event is read with both paths', () {
    final r = TraceResult.fromJson({
      'type': 'trace',
      'id': 77,
      'target': 'deki@zemun',
      'success': true,
      'forward': [
        {'node': 'bora@beograd', 'rssi': -90, 'snr': 6.5},
        {'node': 'deki@zemun', 'rssi': -118, 'snr': -12.25},
      ],
      'back': [
        {'node': 'bora@beograd', 'rssi': -117, 'snr': -11},
        {'node': 'ana@beograd', 'rssi': -88, 'snr': 7},
      ],
    });
    expect(r.success, isTrue);
    expect(r.hops, 2);
    expect(r.back.last.node, 'ana@beograd');
    expect(r.weakest?.snr, -12.25);
  });

  test('a trace without answer has no paths', () {
    final r = TraceResult.fromJson({'id': 3, 'target': 'x@y', 'success': false});
    expect(r.success, isFalse);
    expect(r.forward, isEmpty);
    expect(r.weakest, isNull);
  });
}
