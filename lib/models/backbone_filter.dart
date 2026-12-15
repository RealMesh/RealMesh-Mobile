/// What a backbone node (firmware 0.10.0 and later) stops relaying across
/// subdomains, from the "filter" command. Its own subdomain's traffic and
/// SOS always pass; a client node keeps the list but never applies it.
class BackboneFilter {
  static const List<String> types = ['public', 'channels', 'traces', 'announces'];
  static const int defaultMax = 16;
  static const int maxLength = 40;

  final bool dropPublic;
  final bool dropChannels;
  final bool dropTraces;
  final bool dropAnnounces;

  /// Blocked senders: a whole node (name@subdomain) or a subdomain (@subdomain).
  final List<String> blocked;
  final int max;

  /// The node is a backbone node, so the filter is in use.
  final bool active;

  /// Packets this node kept back so far, from blocked senders and by type.
  final int keptSenders;
  final int keptTypes;

  const BackboneFilter({
    this.dropPublic = false,
    this.dropChannels = false,
    this.dropTraces = false,
    this.dropAnnounces = false,
    this.blocked = const [],
    this.max = defaultMax,
    this.active = false,
    this.keptSenders = 0,
    this.keptTypes = 0,
  });

  factory BackboneFilter.fromJson(Map<String, dynamic> json) {
    bool b(String key) => json[key] == true;
    int n(String key, int fallback) {
      final v = json[key];
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    final list = json['blocked'];
    return BackboneFilter(
      dropPublic: b('public'),
      dropChannels: b('channels'),
      dropTraces: b('traces'),
      dropAnnounces: b('announces'),
      blocked: list is List ? list.map((e) => e.toString()).toList() : const [],
      max: n('max', defaultMax),
      active: b('active'),
      keptSenders: n('keptSenders', 0),
      keptTypes: n('keptTypes', 0),
    );
  }

  bool drops(String type) {
    switch (type) {
      case 'public':
        return dropPublic;
      case 'channels':
        return dropChannels;
      case 'traces':
        return dropTraces;
      case 'announces':
        return dropAnnounces;
    }
    return false;
  }

  bool get isDefault => !dropPublic && !dropChannels && !dropTraces && !dropAnnounces && blocked.isEmpty;
  bool get full => blocked.length >= max;
  int get kept => keptSenders + keptTypes;

  /// The way the firmware stores a pattern: trimmed and lower case.
  static String clean(String pattern) => pattern.trim().toLowerCase();

  /// name@subdomain or @subdomain, letters a-z, digits, _ and - only, as the
  /// firmware checks it.
  static bool validPattern(String pattern) {
    final p = clean(pattern);
    if (p.isEmpty || p.length > maxLength) return false;
    return RegExp(r'^[a-z0-9_-]*@[a-z0-9_-]+$').hasMatch(p);
  }

  /// Why [pattern] can't be added, or null when it can.
  BlockProblem? problemWith(String pattern) {
    final p = clean(pattern);
    if (!validPattern(p)) return BlockProblem.invalid;
    if (blocked.contains(p)) return BlockProblem.duplicate;
    if (full) return BlockProblem.full;
    return null;
  }

  /// A whole subdomain rather than one node.
  static bool isSubdomain(String pattern) => clean(pattern).startsWith('@');
}

enum BlockProblem { invalid, duplicate, full }
