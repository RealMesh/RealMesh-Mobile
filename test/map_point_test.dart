import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/known_node.dart';
import 'package:realmesh_mobile/models/map_point.dart';
import 'package:realmesh_mobile/models/node_settings.dart';

void main() {
  test('reads a node from the map command', () {
    final p = MapPoint.fromJson({
      'address': 'krov@zemun',
      'lat': 44.8432,
      'lon': 20.4011,
      'bat': 76,
      'mv': 3950,
      'temp': 31.5,
      'tAge': 120,
    });
    expect(p.hasPosition, isTrue);
    expect(p.isSelf, isFalse);
    expect(p.ageSeconds, 120);
    expect(p.sensorLine, '76% · 3.95 V · 31.5 °C');
  });

  test('a position needs both coordinates inside the globe', () {
    expect(MapPoint.fromJson({'address': 'a@b', 'lat': 44.0}).hasPosition, isFalse);
    expect(MapPoint.fromJson({'address': 'a@b', 'lat': 95.0, 'lon': 20.0}).hasPosition, isFalse);
    expect(MapPoint.fromJson({'address': 'a@b'}).sensorLine, '');
  });

  test('the map splits placed and unplaced nodes, own node first', () {
    final map = MeshMap(
      self: MapPoint.fromJson({'address': 'ja@beograd', 'shared': false}, isSelf: true),
      nodes: [
        MapPoint.fromJson({'address': 'krov@zemun', 'lat': 44.84, 'lon': 20.40}),
        MapPoint.fromJson({'address': 'ana@beograd', 'bat': 50}),
      ],
    );
    expect(map.all.first.isSelf, isTrue);
    expect(map.placed.map((p) => p.address), ['krov@zemun']);
    expect(map.unplaced.map((p) => p.address), ['ja@beograd', 'ana@beograd']);
  });

  test('known nodes carry battery and position when the announce had them', () {
    final n = KnownNode.fromJson({
      'address': 'krov@zemun',
      'hops': 1,
      'rssi': -90,
      'snr': 4.5,
      'lastHeard': 30,
      'stationary': true,
      'bat': 88,
      'lat': 44.84,
      'lon': 20.40,
    });
    expect(n.batteryPercent, 88);
    expect(n.hasPosition, isTrue);
    expect(KnownNode.fromJson({'address': 'x@y'}).batteryPercent, isNull);
  });

  test('settings know whether the position is shared', () {
    final s = NodeSettings.fromJson({'sharePosition': true, 'hasPosition': false});
    expect(s.sharePosition, isTrue);
    expect(s.hasPosition, isFalse);
    expect(s.copyWith(hasPosition: true).hasPosition, isTrue);
    expect(NodeSettings.fromJson({}).sharePosition, isNull);
  });
}
