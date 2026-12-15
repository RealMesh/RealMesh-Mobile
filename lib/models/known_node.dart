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

  /// From the node's last announce (null when it said nothing)
  final int? batteryPercent;
  final double? temperature;
  final double? latitude;
  final double? longitude;

  /// The node hosts a bulletin board (firmware 0.11.0 announces it).
  final bool hostsBoard;

  /// The node keeps an archive of the public channel (firmware 0.12.0).
  final bool hostsArchive;

  /// How far the node's time is from a phone (firmware 0.13.0 announces
  /// it); null when it didn't send its time.
  final int? timeStratum;

  const KnownNode({
    required this.address,
    required this.hops,
    required this.rssi,
    required this.snr,
    required this.lastHeardSeconds,
    required this.stationary,
    this.batteryPercent,
    this.temperature,
    this.latitude,
    this.longitude,
    this.hostsBoard = false,
    this.hostsArchive = false,
    this.timeStratum,
  });

  factory KnownNode.fromJson(Map<String, dynamic> json) => KnownNode(
        address: json['address']?.toString() ?? '?',
        hops: (json['hops'] as num?)?.toInt() ?? 0,
        rssi: (json['rssi'] as num?)?.toInt() ?? 0,
        snr: (json['snr'] as num?)?.toDouble() ?? 0,
        lastHeardSeconds: (json['lastHeard'] as num?)?.toInt() ?? 0,
        stationary: json['stationary'] == true,
        batteryPercent: (json['bat'] as num?)?.toInt(),
        temperature: (json['temp'] as num?)?.toDouble(),
        latitude: (json['lat'] as num?)?.toDouble(),
        longitude: (json['lon'] as num?)?.toDouble(),
    hostsBoard: json['bbs'] == true,
    hostsArchive: json['archive'] == true,
    timeStratum: (json['stratum'] as num?)?.toInt(),
      );

  /// The node announced that it knows the time.
  bool get knowsTime => timeStratum != null && timeStratum! < 16;

  bool get hasPosition => latitude != null && longitude != null;

  /// True when the node is in direct radio range.
  bool get isNeighbour => hops <= 1;
}
