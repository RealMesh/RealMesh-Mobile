/// A node the connected node has heard on the mesh ("nodes" command).
class KnownNode {
  final String address;
  /// Distance in radio hops: 1 means the node is heard directly.
  final int hops;
  final int rssi;
  final double snr;

  /// Seconds since the node was last heard, at the time of the query.
  final int lastHeardSeconds;
  final bool stationary;

  const KnownNode({
    required this.address,
    required this.hops,
    required this.rssi,
    required this.snr,
    required this.lastHeardSeconds,
    required this.stationary,
  });

  factory KnownNode.fromJson(Map<String, dynamic> json) => KnownNode(
        address: json['address']?.toString() ?? '?',
        hops: (json['hops'] as num?)?.toInt() ?? 0,
        rssi: (json['rssi'] as num?)?.toInt() ?? 0,
        snr: (json['snr'] as num?)?.toDouble() ?? 0,
        lastHeardSeconds: (json['lastHeard'] as num?)?.toInt() ?? 0,
        stationary: json['stationary'] == true,
      );

  /// True when the node is in direct radio range.
  bool get isNeighbour => hops <= 1;
}
