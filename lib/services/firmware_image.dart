import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Checks on a firmware file before it is sent to a node.
class FirmwareImage {
  /// Why the file can't be used, or null when it looks like an app image.
  ///
  /// An ESP32 app image starts with 0xE9, and its app description, with the
  /// magic word 0xABCD5432, follows the first segment header at byte 32.
  /// The bootloader and the full flash image (realmesh-full.bin) start with
  /// the bootloader instead, so they fail the second check.
  static FirmwareProblem? check(Uint8List bytes) {
    if (bytes.length < 1024) return FirmwareProblem.tooSmall;
    if (bytes[0] != 0xE9) return FirmwareProblem.notFirmware;
    if (bytes[32] != 0x32 || bytes[33] != 0x54 || bytes[34] != 0xCD || bytes[35] != 0xAB) {
      return FirmwareProblem.notAppImage;
    }
    return null;
  }

  static String md5Hex(Uint8List bytes) => md5.convert(bytes).toString();

  /// The image cut into pieces of at most [size] bytes, in order.
  static Iterable<Uint8List> chunks(Uint8List bytes, int size) sync* {
    for (var offset = 0; offset < bytes.length; offset += size) {
      final end = offset + size < bytes.length ? offset + size : bytes.length;
      yield Uint8List.sublistView(bytes, offset, end);
    }
  }
}

enum FirmwareProblem { tooSmall, notFirmware, notAppImage }
