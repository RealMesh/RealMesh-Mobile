import 'dart:convert';

/// Joins the framed BLE notifications the firmware sends when a JSON
/// document is longer than one notification can carry.
///
/// A frame looks like `~2/5|<bytes>` (part 2 of 5). A value that does not
/// start with `~` is a whole document. Parts are cut by bytes, so they are
/// joined as bytes and decoded as UTF-8 only once the last part is in.
class FrameAssembler {
  final List<int> _buffer = [];
  int _expectedPart = 1;
  int _totalParts = 0;

  /// Returns the whole document once it is complete, otherwise null.
  String? add(List<int> value) {
    if (value.isEmpty) return null;
    if (value[0] != 0x7E) {
      // Not framed: a short document on its own
      _reset();
      return utf8.decode(value, allowMalformed: true);
    }

    final bar = value.indexOf(0x7C); // '|'
    if (bar < 0 || bar > 12) {
      _reset();
      return null;
    }
    final header = ascii.decode(value.sublist(1, bar), allowInvalid: true);
    final slash = header.indexOf('/');
    final part = int.tryParse(slash < 0 ? '' : header.substring(0, slash));
    final total = int.tryParse(slash < 0 ? '' : header.substring(slash + 1));
    if (part == null || total == null || part < 1 || total < part) {
      _reset();
      return null;
    }

    if (part == 1) {
      _reset();
      _totalParts = total;
    } else if (part != _expectedPart || total != _totalParts) {
      // A frame went missing: drop the half-built document
      _reset();
      return null;
    }

    _buffer.addAll(value.sublist(bar + 1));
    _expectedPart = part + 1;
    if (part < total) return null;

    final text = utf8.decode(_buffer, allowMalformed: true);
    _reset();
    return text;
  }

  void _reset() {
    _buffer.clear();
    _expectedPart = 1;
    _totalParts = 0;
  }
}
