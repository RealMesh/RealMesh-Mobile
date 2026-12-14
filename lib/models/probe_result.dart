/// One neighbour's answer to "who hears me?" (the firmware's "probe" event).
class ProbeNode {
  final String address;

  /// How the neighbour heard our question.
  final int rssiThere;
  final double snrThere;

  /// How we heard its answer.
  final int rssiHere;
  final double snrHere;

  final bool backbone;

  const ProbeNode({
    required this.address,
    required this.rssiThere,
    required this.snrThere,
    required this.rssiHere,
    required this.snrHere,
    this.backbone = false,
  });

  factory ProbeNode.fromJson(Map<String, dynamic> json) => ProbeNode(
        address: json['address']?.toString() ?? '?',
        rssiThere: (json['rssiThere'] as num?)?.toInt() ?? 0,
        snrThere: (json['snrThere'] as num?)?.toDouble() ?? 0,
        rssiHere: (json['rssiHere'] as num?)?.toInt() ?? 0,
        snrHere: (json['snrHere'] as num?)?.toDouble() ?? 0,
        backbone: json['backbone'] == true,
      );

  /// The weaker direction limits the link.
  double get weakerSnr => snrThere < snrHere ? snrThere : snrHere;

  /// Rough quality of the link at SF12, which still decodes near -20 dB.
  LinkQuality get quality {
    final snr = weakerSnr;
    if (snr >= 0) return LinkQuality.good;
    if (snr >= -10) return LinkQuality.fair;
    return LinkQuality.weak;
  }

  /// One direction is much better than the other (more than 6 dB apart):
  /// often a different antenna or transmit power on one side.
  bool get lopsided => (snrThere - snrHere).abs() > 6;
}

enum LinkQuality { good, fair, weak }

/// All answers to one "who hears me?" question, best first.
class ProbeResult {
  final List<ProbeNode> nodes;
  final DateTime at;

  const ProbeResult({required this.nodes, required this.at});

  factory ProbeResult.fromJson(Map<String, dynamic> json, {DateTime? at}) {
    final raw = json['nodes'];
    final list = (raw is List ? raw : const [])
        .whereType<Map>()
        .map((e) => ProbeNode.fromJson(Map<String, dynamic>.from(e)))
        .toList()
      ..sort((a, b) => b.weakerSnr.compareTo(a.weakerSnr));
    return ProbeResult(nodes: list, at: at ?? DateTime.now());
  }

  int get backboneCount => nodes.where((n) => n.backbone).length;
  bool get empty => nodes.isEmpty;
}
