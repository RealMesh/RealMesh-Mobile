/// Where the connected node's time came from (firmware 0.13.0).
enum NodeTimeSource { none, phone, mesh, manual }

/// The node's clock, from the "time" and "setTime" commands.
class NodeTime {
  /// The node knows the time.
  final bool valid;

  /// Seconds since 1970 (UTC) when the node answered; 0 when unknown.
  final int unix;

  /// Local offset in minutes the node shows its time with.
  final int tzMinutes;
  final NodeTimeSource source;

  /// 1 when set from a phone or the console, one more per hop and per day
  /// since; 16 when unknown.
  final int stratum;

  /// Minutes since the node's time was last set.
  final int ageMinutes;
  final int fromPhone;
  final int fromMesh;
  final int refused;

  /// Times this node answered a neighbour that asked for the time.
  final int answers;

  /// Minutes the board and archive caught up after the last restart.
  final int caughtUpMinutes;

  const NodeTime({
    required this.valid,
    this.unix = 0,
    this.tzMinutes = 0,
    this.source = NodeTimeSource.none,
    this.stratum = 16,
    this.ageMinutes = 0,
    this.fromPhone = 0,
    this.fromMesh = 0,
    this.refused = 0,
    this.answers = 0,
    this.caughtUpMinutes = 0,
  });

  static NodeTimeSource _source(Object? name) => switch (name?.toString()) {
    'phone' => NodeTimeSource.phone,
    'mesh' => NodeTimeSource.mesh,
    'cli' || 'manual' => NodeTimeSource.manual,
    _ => NodeTimeSource.none,
  };

  factory NodeTime.fromJson(Map<String, dynamic> json) {
    final unix = (json['unix'] as num?)?.toInt() ?? 0;
    final valid = json['valid'] == true && unix > 0;
    return NodeTime(
      valid: valid,
      unix: valid ? unix : 0,
      tzMinutes: (json['tz'] as num?)?.toInt() ?? 0,
      source: valid ? _source(json['source']) : NodeTimeSource.none,
      stratum: valid ? (json['stratum'] as num?)?.toInt() ?? 16 : 16,
      ageMinutes: (json['ageMin'] as num?)?.toInt() ?? 0,
      fromPhone: (json['fromPhone'] as num?)?.toInt() ?? 0,
      fromMesh: (json['fromMesh'] as num?)?.toInt() ?? 0,
      refused: (json['refused'] as num?)?.toInt() ?? 0,
      answers: (json['answers'] as num?)?.toInt() ?? 0,
      caughtUpMinutes: (json['caughtUpMin'] as num?)?.toInt() ?? 0,
    );
  }

  /// The node's time in UTC, or null when it doesn't know it.
  DateTime? get utc => valid ? DateTime.fromMillisecondsSinceEpoch(unix * 1000, isUtc: true) : null;

  /// How far the node is from [phoneNow] (positive: the node is ahead);
  /// null when it doesn't know the time.
  Duration? offsetFrom(DateTime phoneNow) {
    final t = utc;
    return t?.difference(phoneNow.toUtc());
  }

  /// The node is more than [limit] away from [phoneNow] (or doesn't know the time).
  bool isOff(DateTime phoneNow, {Duration limit = const Duration(minutes: 2)}) {
    final d = offsetFrom(phoneNow);
    return d == null || d.abs() > limit;
  }

  /// The "setTime" arguments that give the node [phoneNow] and its offset.
  static Map<String, dynamic> setTimeArgs(DateTime phoneNow) => {
    'unix': phoneNow.toUtc().millisecondsSinceEpoch ~/ 1000,
    'tz': phoneNow.timeZoneOffset.inMinutes,
  };
}
