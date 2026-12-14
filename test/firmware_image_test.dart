import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/services/firmware_image.dart';

Uint8List appImage(int length) {
  final b = Uint8List(length);
  b[0] = 0xE9;
  b.setRange(32, 36, [0x32, 0x54, 0xCD, 0xAB]);
  return b;
}

void main() {
  test('an app image passes', () {
    expect(FirmwareImage.check(appImage(4096)), isNull);
  });

  test('other files are refused', () {
    expect(FirmwareImage.check(Uint8List(100)), FirmwareProblem.tooSmall);
    expect(FirmwareImage.check(Uint8List(4096)), FirmwareProblem.notFirmware);
    final bootloader = Uint8List(4096)..[0] = 0xE9;
    expect(FirmwareImage.check(bootloader), FirmwareProblem.notAppImage);
  });

  test('chunks cover the whole image in order', () {
    final image = Uint8List.fromList(List.generate(1000, (i) => i % 251));
    final parts = FirmwareImage.chunks(image, 300).toList();
    expect(parts.map((p) => p.length), [300, 300, 300, 100]);
    expect(parts.expand((p) => p).toList(), image.toList());
  });

  test('md5 of a known input', () {
    expect(FirmwareImage.md5Hex(Uint8List.fromList('abc'.codeUnits)), '900150983cd24fb0d6963f7d28e17f72');
  });
}
