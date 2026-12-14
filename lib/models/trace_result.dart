/// One step of a traceroute: the node that heard the previous hop.
class TraceHop {
  final String node;
  final int rssi;
  final double snr;

  const TraceHop({required this.node, required this.rssi, required this.snr});

  factory TraceHop.fromJson(Map<String, dynamic> json) => TraceHop(
        node: json['node']?.toString() ?? '?',
        rssi: (json['rssi'] as num?)?.toInt() ?? 0,
        snr: (json['snr'] as num?)?.toDouble() ?? 0,
      );
}

/// Result of the node's "trace" command: the path to the target and back.
class TraceResult {
  final int id;
  final String target;
  final bool success;
  final List<TraceHop> forward;
  final List<TraceHop> back;

  const TraceResult({
    required this.id,
    required this.target,
    required this.success,
    this.forward = const [],
    this.back = const [],
  });

  /// Hops to the target (1 = direct neighbour).
  int get hops => forward.length;

  /// The weakest link on the way there or back, the one that limits the path.
  TraceHop? get weakest {
    final all = [...forward, ...back];
    if (all.isEmpty) return null;
    return all.reduce((a, b) => a.snr <= b.snr ? a : b);
  }

  factory TraceResult.fromJson(Map<String, dynamic> json) {
    List<TraceHop> hops(String key) => (json[key] is List ? json[key] as List : const [])
        .whereType<Map>()
        .map((e) => TraceHop.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return TraceResult(
      id: (json['id'] as num?)?.toInt() ?? 0,
      target: json['target']?.toString() ?? '',
      success: json['success'] == true,
      forward: hops('forward'),
      back: hops('back'),
    );
  }
}
