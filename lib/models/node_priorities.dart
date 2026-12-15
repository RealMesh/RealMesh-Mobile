/// The node's priorities by message type (firmware 0.9.0 and later), from
/// the "priorities" command. Higher goes first; 200 and up stay for
/// important messages and SOS.
class NodePriorities {
  static const int defaultPublic = 64;
  static const int defaultChannel = 64;
  static const int defaultDirect = 128;
  static const int defaultAnnounce = 32;
  static const int defaultGlobalCap = 128;

  final int publicMsg;
  final int channel;
  final int direct;
  final int announce;

  /// A backbone node lowers other subdomains' direct messages to this.
  final int globalCap;

  /// Limits the node reports, with the firmware's own values as fallback.
  final int min;
  final int max;
  final int directMin;
  final int capMin;
  final int capMax;
  final int important;

  /// Messages this node lowered as a backbone node.
  final int capped;

  const NodePriorities({
    this.publicMsg = defaultPublic,
    this.channel = defaultChannel,
    this.direct = defaultDirect,
    this.announce = defaultAnnounce,
    this.globalCap = defaultGlobalCap,
    this.min = 1,
    this.max = 199,
    this.directMin = 64,
    this.capMin = 64,
    this.capMax = 254,
    this.important = 200,
    this.capped = 0,
  });

  factory NodePriorities.fromJson(Map<String, dynamic> json) {
    int n(String key, int fallback) {
      final v = json[key];
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    return NodePriorities(
      publicMsg: n('public', defaultPublic),
      channel: n('channel', defaultChannel),
      direct: n('direct', defaultDirect),
      announce: n('announce', defaultAnnounce),
      globalCap: n('globalCap', defaultGlobalCap),
      min: n('min', 1),
      max: n('max', 199),
      directMin: n('directMin', 64),
      capMin: n('capMin', 64),
      capMax: n('capMax', 254),
      important: n('important', 200),
      capped: n('capped', 0),
    );
  }

  bool get isDefault =>
      publicMsg == defaultPublic &&
      channel == defaultChannel &&
      direct == defaultDirect &&
      announce == defaultAnnounce &&
      globalCap == defaultGlobalCap;

  /// The allowed range for one field, by its command key.
  (int, int) rangeOf(String key) {
    switch (key) {
      case 'direct':
        return (directMin, max);
      case 'globalCap':
        return (capMin, capMax);
      default:
        return (min, max);
    }
  }

  int valueOf(String key) {
    switch (key) {
      case 'public':
        return publicMsg;
      case 'channel':
        return channel;
      case 'direct':
        return direct;
      case 'announce':
        return announce;
      case 'globalCap':
        return globalCap;
    }
    throw ArgumentError(key);
  }

  static const List<String> keys = ['public', 'channel', 'direct', 'announce', 'globalCap'];

  /// Reads the typed values. Returns the keys whose text is not a number in
  /// range; empty when all are fine.
  List<String> invalid(Map<String, String> typed) {
    final bad = <String>[];
    for (final key in keys) {
      final text = typed[key];
      if (text == null) continue;
      final value = int.tryParse(text.trim());
      final (lo, hi) = rangeOf(key);
      if (value == null || value < lo || value > hi) bad.add(key);
    }
    return bad;
  }

  /// Only the values that differ from these, for "setPriorities".
  /// Call [invalid] first; text that isn't a number is left out.
  Map<String, dynamic> changes(Map<String, String> typed) {
    final out = <String, dynamic>{};
    for (final key in keys) {
      final value = int.tryParse(typed[key]?.trim() ?? '');
      if (value != null && value != valueOf(key)) out[key] = value;
    }
    return out;
  }
}
