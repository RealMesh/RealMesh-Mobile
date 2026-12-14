import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/admin_answer.dart';

void main() {
  test('status answer lists its values in order', () {
    final a = AdminAnswer.fromEvent({
      'type': 'adminReply',
      'from': 'toranj@zemun',
      'tag': 7,
      'reply': {'c': 'status', 'up': 7500, 'v': '0.5.0', 'tx': 20, 'bat': 81, 'role': 'backbone'},
    });
    expect(a.ok, isTrue);
    expect(a.fields.map((f) => f.key).toList(), ['v', 'role', 'tx', 'bat', 'up']);
    expect(a.fields.last.value, '2 h 5 min');
    expect(a.fields[2].value, '20 dBm');
  });

  test('refusals and failures are not ok', () {
    expect(AdminAnswer.fromEvent({'reply': {'c': 'set', 'err': 'not allowed'}}).refused, 'not allowed');
    expect(AdminAnswer.fromEvent({'text': 'garbage'}).ok, isFalse);
    expect(const AdminAnswer(error: 'timeout').ok, isFalse);
  });

  test('air answer: noise and signal in dBm, airtime in seconds, sent is a count', () {
    final a = AdminAnswer.fromEvent({
      'reply': {'c': 'air', 'nf': -118, 'rssi': -97, 'rx': 420, 'rxErr': 3, 'busy': 12, 'sent': 88,
        'sendErr': 0, 'airS': 41, 'duty': 11, 'fwd': 60, 'skip': 25, 'again': 2, 'dup': 300, 'nodes': 9},
    });
    final f = Map.fromEntries(a.fields);
    expect(a.fields.first.key, 'nf');
    expect(f['nf'], '-118 dBm');
    expect(f['rssi'], '-97 dBm');
    expect(f['airS'], '41 s');
    expect(f['duty'], '11%');
    expect(f['sent'], '88');
    expect(a.fields.map((e) => e.key), containsAllInOrder(['nf', 'rssi', 'airS', 'duty', 'rx', 'sent', 'nodes']));
  });
}
