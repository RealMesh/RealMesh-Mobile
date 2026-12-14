import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/models/mesh_message.dart';

void main() {
  test('finds the position in a node SOS text', () {
    final p = positionInText('SOS! Treba mi pomoc. Pozicija 44.81234,20.45678 (pre 3 min)');
    expect(p, isNotNull);
    expect(p!.lat, closeTo(44.81234, 1e-9));
    expect(p.lon, closeTo(20.45678, 1e-9));
  });

  test('no position in a plain SOS', () {
    expect(positionInText('SOS! Pozicija nepoznata'), isNull);
  });
}
