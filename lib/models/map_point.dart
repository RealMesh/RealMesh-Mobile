/// A node on the map: the connected node itself, or one whose announce
/// carried a position, battery or temperature ("map" command).
class MapPoint {
  final String address;
  final double? latitude;
  final double? longitude;
  final int? batteryPercent;
  final int? millivolts;
  final double? temperature;

  /// Seconds since its announce was heard (0 for the connected node)
  final int ageSeconds;
  final bool backbone;
  final bool isSelf;

  /// Only for the connected node: whether its position is shared
  final bool shared;

  const MapPoint({
    required this.address,
    this.latitude,
    this.longitude,
    this.batteryPercent,
    this.millivolts,
    this.temperature,
    this.ageSeconds = 0,
    this.backbone = false,
    this.isSelf = false,
    this.shared = false,
  });

  factory MapPoint.fromJson(Map<String, dynamic> json, {bool isSelf = false}) {
    double? coord(String key, double limit) {
      final v = (json[key] as num?)?.toDouble();
      return v != null && v.abs() <= limit ? v : null;
    }

    final lat = coord('lat', 90);
    final lon = coord('lon', 180);
    final bothOrNone = lat != null && lon != null;
    return MapPoint(
      address: json['address']?.toString() ?? '?',
      latitude: bothOrNone ? lat : null,
      longitude: bothOrNone ? lon : null,
      batteryPercent: (json['bat'] as num?)?.toInt(),
      millivolts: (json['mv'] as num?)?.toInt(),
      temperature: (json['temp'] as num?)?.toDouble(),
      ageSeconds: (json['tAge'] as num?)?.toInt() ?? 0,
      backbone: json['backbone'] == true,
      isSelf: isSelf,
      shared: json['shared'] == true,
    );
  }

  bool get hasPosition => latitude != null && longitude != null;

  /// One line with what is known: "82% · 3.95 V · 31.5 °C"
  String get sensorLine {
    final parts = <String>[
      if (batteryPercent != null) '$batteryPercent%',
      if (millivolts != null) '${(millivolts! / 1000).toStringAsFixed(2)} V',
      if (temperature != null) '${temperature!.toStringAsFixed(1)} °C',
    ];
    return parts.join(' · ');
  }
}

/// What the "map" command returns, all pages together.
class MeshMap {
  final MapPoint? self;
  final List<MapPoint> nodes;

  const MeshMap({this.self, this.nodes = const []});

  List<MapPoint> get all => [if (self != null) self!, ...nodes];
  List<MapPoint> get placed => all.where((p) => p.hasPosition).toList();
  List<MapPoint> get unplaced => all.where((p) => !p.hasPosition).toList();
}
