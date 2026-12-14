import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/services/frame_assembler.dart';

List<List<int>> frame(String json, int size) {
  final bytes = utf8.encode(json);
  final parts = <List<int>>[];
  final total = (bytes.length + size - 1) ~/ size;
  for (var i = 0; i < total; i++) {
    final end = (i + 1) * size < bytes.length ? (i + 1) * size : bytes.length;
    parts.add([...ascii.encode('~${i + 1}/$total|'), ...bytes.sublist(i * size, end)]);
  }
  return parts;
}

void main() {
  test('passes short documents through', () {
    final a = FrameAssembler();
    expect(a.add(utf8.encode('{"a":1}')), '{"a":1}');
  });

  test('joins frames cut inside a Cyrillic letter', () {
    final a = FrameAssembler();
    const json = '{"message":"Помаже Бог, како сте? Ово је дужа порука преко мреже."}';
    final parts = frame(json, 7); // 7 bytes cuts two-byte letters in half
    String? result;
    for (final p in parts) {
      result = a.add(p);
    }
    expect(result, json);
  });

  test('drops a document with a missing frame', () {
    final a = FrameAssembler();
    final parts = frame('{"message":"${'x' * 50}"}', 20);
    expect(parts.length, greaterThan(2));
    expect(a.add(parts[0]), isNull);
    expect(a.add(parts[2]), isNull); // part 2 never arrived
    expect(a.add(utf8.encode('{"ok":true}')), '{"ok":true}');
  });
}
