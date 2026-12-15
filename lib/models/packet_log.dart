/// The node's packet log (firmware 0.16.0): the last packets it heard, sent
/// or dropped, read with the `packetLog` command.
library;

enum PacketDirection { received, sent, dropped }

class PacketLogEntry {
  final int seq;
  final int ageMs;
  final PacketDirection direction;
  final String type;
  final int typeCode;
  final int id;
  final int part;
  final int hops;
  final int maxHops;
  final int length;
  final int priority;
  final String from;
  final String to;
  final int? rssi;
  final double? snr;
  final String? reason;

  /// When the phone read it, so ages keep counting on screen
  final DateTime readAt;

  const PacketLogEntry({
    required this.seq,
    required this.ageMs,
    required this.direction,
    required this.type,
    this.typeCode = 0,
    this.id = 0,
    this.part = 0,
    this.hops = 0,
    this.maxHops = 0,
    this.length = 0,
    this.priority = 0,
    this.from = '',
    this.to = '',
    this.rssi,
    this.snr,
    this.reason,
    required this.readAt,
  });

  static PacketLogEntry? fromJson(Map<String, dynamic> j, {DateTime? readAt}) {
    final seq = j['seq'];
    if (seq is! num || seq <= 0) return null;
    final dir = switch (j['dir']) {
      'R' => PacketDirection.received,
      'T' => PacketDirection.sent,
      'D' => PacketDirection.dropped,
      _ => null,
    };
    if (dir == null) return null;
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return PacketLogEntry(
      seq: seq.toInt(),
      ageMs: n('ageMs'),
      direction: dir,
      type: j['type']?.toString() ?? '?',
      typeCode: n('typeCode'),
      id: n('id'),
      part: n('part'),
      hops: n('hops'),
      maxHops: n('maxHops'),
      length: n('len'),
      priority: n('prio'),
      from: j['from']?.toString() ?? '',
      to: j['to']?.toString() ?? '',
      rssi: (j['rssi'] as num?)?.toInt(),
      snr: (j['snr'] as num?)?.toDouble(),
      reason: dir == PacketDirection.dropped ? (j['reason']?.toString() ?? '') : null,
      readAt: readAt ?? DateTime.now(),
    );
  }

  /// When the node logged it, by the phone's clock
  DateTime get at => readAt.subtract(Duration(milliseconds: ageMs));

  String get idHex => id.toRadixString(16).padLeft(8, '0');

  /// An ACK or a control packet, as opposed to a message someone wrote
  bool get isControl => type != 'DATA';
}

/// One answer of the `packetLog` command
class PacketLogPage {
  final List<PacketLogEntry> entries;
  final int lastSeq;
  final int oldestSeq;
  final int lost;
  final bool more;
  final bool on;
  final int capacity;
  final int received;
  final int sent;
  final int dropped;
  final Map<String, int> drops;

  const PacketLogPage({
    required this.entries,
    required this.lastSeq,
    this.oldestSeq = 0,
    this.lost = 0,
    this.more = false,
    this.on = true,
    this.capacity = 48,
    this.received = 0,
    this.sent = 0,
    this.dropped = 0,
    this.drops = const {},
  });

  static PacketLogPage? fromJson(Map<String, dynamic> j, {DateTime? readAt}) {
    final last = j['lastSeq'];
    if (last is! num) return null;
    final at = readAt ?? DateTime.now();
    final list = <PacketLogEntry>[];
    final raw = j['entries'];
    if (raw is List) {
      for (final e in raw) {
        if (e is Map) {
          final entry = PacketLogEntry.fromJson(Map<String, dynamic>.from(e), readAt: at);
          if (entry != null) list.add(entry);
        }
      }
    }
    list.sort((a, b) => a.seq.compareTo(b.seq));
    final drops = <String, int>{};
    final rawDrops = j['drops'];
    if (rawDrops is Map) {
      rawDrops.forEach((k, v) {
        if (v is num && v > 0) drops[k.toString()] = v.toInt();
      });
    }
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return PacketLogPage(
      entries: list,
      lastSeq: last.toInt(),
      oldestSeq: n('oldestSeq'),
      lost: n('lost'),
      more: j['more'] == true,
      on: j['on'] != false,
      capacity: (j['capacity'] as num?)?.toInt() ?? 48,
      received: n('received'),
      sent: n('sent'),
      dropped: n('dropped'),
      drops: drops,
    );
  }
}

/// What the phone has read so far: entries merged by sequence number, newest
/// last, with a count of entries the node dropped before the phone read them.
class PacketLogBook {
  static const int keep = 300;

  final List<PacketLogEntry> entries = [];
  int lastSeq = 0;
  int lost = 0;
  bool on = true;
  int received = 0;
  int sent = 0;
  int dropped = 0;
  Map<String, int> drops = const {};

  /// Where the next read starts, or null before the first read
  int? get since => _read ? lastSeq : null;
  bool _read = false;

  /// Adds one page. A page whose lastSeq went backwards means the node
  /// restarted: what the phone kept no longer matches, so it starts over.
  /// Returns the number of new entries.
  int add(PacketLogPage page) {
    if (_read && page.lastSeq < lastSeq) {
      entries.clear();
      lost = 0;
    }
    final seen = entries.isEmpty ? 0 : entries.last.seq;
    var added = 0;
    for (final e in page.entries) {
      if (e.seq > seen) {
        entries.add(e);
        added++;
      }
    }
    if (entries.length > keep) entries.removeRange(0, entries.length - keep);
    lost += page.lost;
    final newest = page.entries.isEmpty ? page.lastSeq : page.entries.last.seq;
    lastSeq = page.more ? newest : page.lastSeq;
    on = page.on;
    received = page.received;
    sent = page.sent;
    dropped = page.dropped;
    drops = page.drops;
    _read = true;
    return added;
  }

  void clear() {
    entries.clear();
    lost = 0;
  }

  List<PacketLogEntry> filtered(PacketDirection? only, {bool hideControl = false}) => [
    for (final e in entries.reversed)
      if ((only == null || e.direction == only) && !(hideControl && e.isControl)) e,
  ];
}
