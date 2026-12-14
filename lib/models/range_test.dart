/// One probe of a range test: a trace to the target node. "There" is how
/// the target heard the last hop on the way there, "back" how our node
/// heard the last hop on the way back.
class RangeProbe {
  final DateTime at;
  final bool success;
  final int hops;
  final int rssiThere;
  final double snrThere;
  final int rssiBack;
  final double snrBack;

  /// Where the phone was, if location permission was given
  final double? latitude;
  final double? longitude;

  const RangeProbe({
    required this.at,
    required this.success,
    this.hops = 0,
    this.rssiThere = 0,
    this.snrThere = 0,
    this.rssiBack = 0,
    this.snrBack = 0,
    this.latitude,
    this.longitude,
  });

  factory RangeProbe.fromJson(Map<String, dynamic> json, {DateTime? at, double? latitude, double? longitude}) {
    int i(String k) => (json[k] as num?)?.toInt() ?? 0;
    double d(String k) => (json[k] as num?)?.toDouble() ?? 0;
    return RangeProbe(
      at: at ?? DateTime.now(),
      success: json['success'] == true,
      hops: i('hops'),
      rssiThere: i('rssiThere'),
      snrThere: d('snrThere'),
      rssiBack: i('rssiBack'),
      snrBack: d('snrBack'),
      latitude: latitude,
      longitude: longitude,
    );
  }

  RangeProbe withPosition(double? lat, double? lon) => RangeProbe(
        at: at,
        success: success,
        hops: hops,
        rssiThere: rssiThere,
        snrThere: snrThere,
        rssiBack: rssiBack,
        snrBack: snrBack,
        latitude: lat,
        longitude: lon,
      );
}

/// Totals the node keeps for the whole test
class RangeTestSummary {
  final int sent;
  final int answered;
  final int count;
  final int lossPercent;
  final int? avgRssi;
  final int? minRssi;
  final int? maxRssi;
  final double? avgSnr;

  const RangeTestSummary({
    this.sent = 0,
    this.answered = 0,
    this.count = 0,
    this.lossPercent = 0,
    this.avgRssi,
    this.minRssi,
    this.maxRssi,
    this.avgSnr,
  });

  factory RangeTestSummary.fromJson(Map<String, dynamic> json) {
    int? oi(String k) => (json[k] as num?)?.toInt();
    return RangeTestSummary(
      sent: oi('sent') ?? 0,
      answered: oi('answered') ?? 0,
      count: oi('count') ?? 0,
      lossPercent: oi('lossPercent') ?? 0,
      avgRssi: oi('avgRssi'),
      minRssi: oi('minRssi'),
      maxRssi: oi('maxRssi'),
      avgSnr: (json['avgSnr'] as num?)?.toDouble(),
    );
  }
}

class RangeTestSession {
  final String target;
  final int count;
  final int intervalSeconds;
  final DateTime startedAt;
  final List<RangeProbe> probes = [];
  RangeTestSummary summary = const RangeTestSummary();
  bool active = true;
  bool stopped = false;

  RangeTestSession({
    required this.target,
    required this.count,
    required this.intervalSeconds,
    DateTime? startedAt,
  }) : startedAt = startedAt ?? DateTime.now();

  /// The probes as CSV, one line each, for a spreadsheet or a map tool
  String toCsv() {
    final lines = <String>['time,target,answered,hops,rssi_there,snr_there,rssi_back,snr_back,lat,lon'];
    for (final p in probes) {
      lines.add([
        p.at.toIso8601String(),
        target,
        p.success ? 1 : 0,
        p.success ? p.hops : '',
        p.success ? p.rssiThere : '',
        p.success ? p.snrThere.toStringAsFixed(1) : '',
        p.success ? p.rssiBack : '',
        p.success ? p.snrBack.toStringAsFixed(1) : '',
        p.latitude?.toStringAsFixed(6) ?? '',
        p.longitude?.toStringAsFixed(6) ?? '',
      ].join(','));
    }
    return '${lines.join('\n')}\n';
  }
}
