/// One message in a node's archive of the public channel (firmware 0.12.0).
class ArchiveMessage {
  final int id;
  final String author;
  final String text;

  /// Minutes before the node answered, counted on the archive's clock
  /// (time the node was switched off is not counted).
  final int ageMinutes;
  final bool own;
  final bool sos;

  const ArchiveMessage({
    required this.id,
    required this.author,
    required this.text,
    this.ageMinutes = 0,
    this.own = false,
    this.sos = false,
  });

  factory ArchiveMessage.fromJson(Map<String, dynamic> json) => ArchiveMessage(
    id: (json['id'] as num?)?.toInt() ?? 0,
    author: json['author']?.toString() ?? '?',
    text: json['text']?.toString() ?? '',
    ageMinutes: (json['age'] as num?)?.toInt() ?? 0,
    own: json['own'] == true,
    sos: json['sos'] == true,
  );
}

/// The archive the connected node keeps of "svet", from the "archive"
/// command: settings, counters and one page of messages (newest first).
class MessageArchive {
  final bool enabled;
  final bool everything; // false: only the node's own subdomain
  final String language; // "sr" or "en": the language of its answers
  final int count;
  final int bytes;
  final int maxBytes;
  final int recorded;
  final int skipped;
  final int answered;
  final int refused;
  final int errors;

  /// Messages matching the search (all of them without one).
  final int total;

  /// How far back a search can page (the node's MAX_WINDOW).
  final int window;
  final List<ArchiveMessage> messages;

  const MessageArchive({
    this.enabled = false,
    this.everything = false,
    this.language = 'sr',
    this.count = 0,
    this.bytes = 0,
    this.maxBytes = 0,
    this.recorded = 0,
    this.skipped = 0,
    this.answered = 0,
    this.refused = 0,
    this.errors = 0,
    this.total = 0,
    this.window = 512,
    this.messages = const [],
  });

  factory MessageArchive.fromJson(Map<String, dynamic> json) {
    int n(String key, int fallback) {
      final v = json[key];
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    final list = json['messages'];
    return MessageArchive(
      enabled: json['enabled'] == true,
      everything: json['scope'] == 'all',
      language: json['language'] == 'en' ? 'en' : 'sr',
      count: n('count', 0),
      bytes: n('bytes', 0),
      maxBytes: n('maxBytes', 0),
      recorded: n('recorded', 0),
      skipped: n('skipped', 0),
      answered: n('answered', 0),
      refused: n('refused', 0),
      errors: n('errors', 0),
      total: n('total', 0),
      window: n('window', 512),
      messages: list is List
          ? list.whereType<Map>().map((m) => ArchiveMessage.fromJson(Map<String, dynamic>.from(m))).toList()
          : const [],
    );
  }

  /// The next page added to what is loaded; a message is never listed twice
  /// (new ones may arrive between pages and push older ones along).
  MessageArchive withMore(MessageArchive page) {
    final seen = {for (final m in messages) m.id};
    return MessageArchive(
      enabled: page.enabled,
      everything: page.everything,
      language: page.language,
      count: page.count,
      bytes: page.bytes,
      maxBytes: page.maxBytes,
      recorded: page.recorded,
      skipped: page.skipped,
      answered: page.answered,
      refused: page.refused,
      errors: page.errors,
      total: page.total,
      window: page.window,
      messages: [...messages, ...page.messages.where((m) => !seen.contains(m.id))],
    );
  }

  /// No more pages to ask for.
  bool get complete => messages.length >= (total < window ? total : window);

  /// Share of the flash space in use, 0 to 1.
  double get used => maxBytes <= 0 ? 0 : (bytes / maxBytes).clamp(0, 1).toDouble();
}

/// Commands an archive understands, in the words for [languageCode] (it
/// takes both languages whatever it answers in).
class ArchiveCommands {
  final String archive;
  final String find;
  final String from;

  const ArchiveCommands._(this.archive, this.find, this.from);

  static const serbian = ArchiveCommands._('архива', 'тражи ', 'од ');
  static const english = ArchiveCommands._('archive', 'find ', 'from ');

  static ArchiveCommands forLanguage(String languageCode) => languageCode == 'sr' ? serbian : english;

  String full(int id) => '$archive #$id';
}
