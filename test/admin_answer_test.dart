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
}
