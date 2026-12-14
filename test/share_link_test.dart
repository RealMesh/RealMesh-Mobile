import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/services/share_link.dart';

void main() {
  test('channel link goes there and back', () {
    const link = ShareLink.channel('porodica', 'AQgPFh0kKzI5QEdOVVxjag');
    final parsed = ShareLink.parse(link.toString());
    expect(parsed?.isChannel, isTrue);
    expect(parsed?.name, 'porodica');
    expect(parsed?.key, 'AQgPFh0kKzI5QEdOVVxjag');
  });

  test('contact link', () {
    const link = ShareLink.contact('ana@beograd');
    expect(link.toString(), 'realmesh://contact?addr=ana%40beograd');
    expect(ShareLink.parse(link.toString())?.name, 'ana@beograd');
  });

  test('other codes are refused', () {
    expect(ShareLink.parse('https://example.com'), isNull);
    expect(ShareLink.parse('realmesh://channel?name=X!&key=abc'), isNull);
    expect(ShareLink.parse('realmesh://contact?addr=nope'), isNull);
  });
}
