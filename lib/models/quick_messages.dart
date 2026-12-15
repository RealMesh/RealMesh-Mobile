import 'dart:convert';

import 'mesh_message.dart';

/// Why a quick message text is refused, checked the same way as the node.
enum QuickTextProblem { empty, tooLong, lineBreak }

/// Why a whole list is refused.
enum QuickListProblem { none, noTexts, tooMany }

/// The texts the node's button sends without a phone (firmware 0.14.0 and
/// later), from the "quickMessages" command.
class QuickMessages {
  static const List<String> defaults = [
    'OK',
    'Stizem uskoro',
    'Gde si?',
    'Sve je u redu',
    'Javi se kad mozes',
    'Treba mi pomoc',
    'Kasnim malo',
    'Hvala!',
  ];

  final List<String> texts;

  /// True when the node still has its own texts.
  final bool isDefault;

  /// Limits the node reports, with the firmware's own values as fallback.
  final int max;
  final int maxBytes;

  const QuickMessages({this.texts = defaults, this.isDefault = true, this.max = 8, this.maxBytes = 60});

  factory QuickMessages.fromJson(Map<String, dynamic> json) {
    int n(String key, int fallback) {
      final v = json[key];
      return v is num && v > 0 ? v.toInt() : fallback;
    }

    final raw = json['texts'];
    final texts = raw is List ? raw.map((t) => t.toString()).toList() : <String>[];
    return QuickMessages(
      texts: texts.isEmpty ? defaults : List.unmodifiable(texts),
      isDefault: json['default'] == true || texts.isEmpty,
      max: n('max', 8),
      maxBytes: n('maxBytes', 60),
    );
  }

  /// What is wrong with one text as typed, or null when the node takes it.
  /// Spaces at either end don't count; the node trims them.
  QuickTextProblem? problemWith(String text) {
    final t = text.trim();
    if (t.isEmpty) return QuickTextProblem.empty;
    if (utf8.encode(t).length > maxBytes) return QuickTextProblem.tooLong;
    if (t.codeUnits.any((c) => c < 0x20 || c == 0x7F)) return QuickTextProblem.lineBreak;
    return null;
  }

  /// What is wrong with the list as a whole.
  QuickListProblem problemWithList(List<String> list) {
    if (list.isEmpty) return QuickListProblem.noTexts;
    if (list.length > max) return QuickListProblem.tooMany;
    return QuickListProblem.none;
  }

  /// The trimmed list to send, or null when the node would refuse it.
  List<String>? cleaned(List<String> list) {
    if (problemWithList(list) != QuickListProblem.none) return null;
    if (list.any((t) => problemWith(t) != null)) return null;
    return list.map((t) => t.trim()).toList();
  }

  /// True when [list], once trimmed, is what the node already has.
  bool sameAs(List<String> list) {
    final c = list.map((t) => t.trim()).toList();
    if (c.length != texts.length) return false;
    for (var i = 0; i < c.length; i++) {
      if (c[i] != texts[i]) return false;
    }
    return true;
  }

  /// Bytes left for a text, so the editor can count down.
  int bytesLeft(String text) => maxBytes - utf8.encode(text.trim()).length;
}

/// A quick message the node sent, from the "quickSent" event or the answer
/// to "sendQuick", as a message in the app's history.
MeshMessage quickSentMessage(Map<String, dynamic> json, {required String ownAddress, DateTime? at}) {
  final to = json['to']?.toString() ?? '';
  final public = to.isEmpty || to == 'svet' || to == '@';
  return MeshMessage(
    id: (json['id'] as num?)?.toInt() ?? 0,
    from: ownAddress,
    to: public ? 'svet' : to,
    text: json['text']?.toString() ?? '',
    isPublic: public,
    isOutgoing: true,
    timestamp: at ?? DateTime.now(),
    // Direct messages get a receipt later, like any other
    status: public ? MessageStatus.broadcast : MessageStatus.queued,
  );
}
