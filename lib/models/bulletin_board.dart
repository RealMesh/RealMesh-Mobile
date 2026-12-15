/// One post on a node's bulletin board (firmware 0.11.0).
class BoardPost {
  final int id;
  final String author;
  final String? topic;
  final String text;

  /// Minutes since it was posted, when the node answered.
  final int ageMinutes;

  const BoardPost({required this.id, required this.author, required this.text, this.topic, this.ageMinutes = 0});

  factory BoardPost.fromJson(Map<String, dynamic> json) {
    final topic = json['topic']?.toString();
    return BoardPost(
      id: (json['id'] as num?)?.toInt() ?? 0,
      author: json['author']?.toString() ?? '?',
      topic: topic == null || topic.isEmpty ? null : topic,
      text: json['text']?.toString() ?? '',
      ageMinutes: (json['age'] as num?)?.toInt() ?? 0,
    );
  }
}

/// The bulletin board the connected node hosts, from the "board" command.
/// People use it by sending the node direct messages; the owner sets it up
/// and tidies it here.
class BulletinBoard {
  static const List<int> ageChoices = [3, 7, 14, 30, 0]; // 0: kept until the board is full

  final bool enabled;
  final String language; // "sr" or "en": the language of its answers
  final int maxAgeDays;
  final int answered;
  final int refused;
  final int max;

  /// Posts the node holds; [posts] can be fewer while pages are loading.
  final int count;

  /// Newest first.
  final List<BoardPost> posts;

  const BulletinBoard({
    this.enabled = false,
    this.language = 'sr',
    this.maxAgeDays = 14,
    this.answered = 0,
    this.refused = 0,
    this.max = 40,
    this.count = 0,
    this.posts = const [],
  });

  factory BulletinBoard.fromJson(Map<String, dynamic> json) {
    int n(String key, int fallback) {
      final v = json[key];
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    final list = json['posts'];
    return BulletinBoard(
      enabled: json['enabled'] == true,
      language: json['language'] == 'en' ? 'en' : 'sr',
      maxAgeDays: n('maxAgeDays', 14),
      answered: n('answered', 0),
      refused: n('refused', 0),
      max: n('max', 40),
      count: n('count', 0),
      posts: list is List
          ? list.whereType<Map>().map((m) => BoardPost.fromJson(Map<String, dynamic>.from(m))).toList()
          : const [],
    );
  }

  /// This page's posts added to the ones already loaded (a post is never
  /// listed twice, even if the board changed between pages).
  BulletinBoard withMore(BulletinBoard page) {
    final seen = {for (final p in posts) p.id};
    return BulletinBoard(
      enabled: page.enabled,
      language: page.language,
      maxAgeDays: page.maxAgeDays,
      answered: page.answered,
      refused: page.refused,
      max: page.max,
      count: page.count,
      posts: [...posts, ...page.posts.where((p) => !seen.contains(p.id))],
    );
  }

  bool get complete => posts.length >= count;

  /// Topics in use, most posts first.
  List<MapEntry<String, int>> get topics {
    final counts = <String, int>{};
    for (final p in posts) {
      if (p.topic != null) counts[p.topic!] = (counts[p.topic!] ?? 0) + 1;
    }
    final list = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  /// The ages offered, with the node's own value added if it isn't one of them.
  List<int> get ageOptions => ageChoices.contains(maxAgeDays)
      ? ageChoices
      : ([...ageChoices.where((d) => d != 0), maxAgeDays, 0]..sort(_ageOrder));

  static int _ageOrder(int a, int b) => (a == 0 ? 1 << 20 : a).compareTo(b == 0 ? 1 << 20 : b);
}

/// Commands a board understands, in the words for [languageCode] (the
/// board takes both languages whatever it answers in).
class BoardCommands {
  final String list;
  final String newPosts;
  final String topics;
  final String help;
  final String post;

  const BoardCommands._(this.list, this.newPosts, this.topics, this.help, this.post);

  static const serbian = BoardCommands._('листа', 'ново', 'теме', 'помоћ', 'објави ');
  static const english = BoardCommands._('list', 'new', 'topics', 'help', 'post ');

  static BoardCommands forLanguage(String languageCode) => languageCode == 'sr' ? serbian : english;

  String read(int id) => '${identical(this, serbian) ? 'читај' : 'read'} $id';
}
