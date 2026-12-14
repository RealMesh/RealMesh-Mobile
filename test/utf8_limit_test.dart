import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/screens/messages_screen.dart';

void main() {
  test('limit counts UTF-8 bytes, so Cyrillic letters count twice', () {
    final f = Utf8LengthLimitingTextInputFormatter(6);
    const empty = TextEditingValue.empty;
    expect(f.formatEditUpdate(empty, const TextEditingValue(text: 'abcdef')).text, 'abcdef');
    expect(f.formatEditUpdate(empty, const TextEditingValue(text: 'шта')).text, 'шта');
    // A paste that doesn't fit is cut at a whole letter
    expect(f.formatEditUpdate(empty, const TextEditingValue(text: 'шташта')).text, 'шта');
    // Typing past the limit keeps the old text
    const old = TextEditingValue(text: 'шта');
    expect(f.formatEditUpdate(old, const TextEditingValue(text: 'штаx')).text, 'шта');
  });
}
