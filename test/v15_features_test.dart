import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/waypoint.dart';
import 'package:realmesh_mobile/screens/waypoint_sheets.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

// A "waypoint" event as firmware 0.15.0's waypointToJson builds it
Map<String, dynamic> _wp({
  int id = 0x1a2b,
  String author = 'ana@test',
  double lat = 45.2671234,
  double lon = 19.8330567,
  String name = 'Код моста',
  String note = 'Ponesi vodu; ima mesta',
  String icon = 'f',
  int expires = 0,
  String to = '',
  bool deleted = false,
}) => {
  'type': 'waypoint',
  'id': id,
  'author': author,
  'lat': lat,
  'lon': lon,
  'name': name,
  'note': note,
  'icon': icon,
  'expires': expires,
  'to': to,
  'ageSec': 4,
  'deleted': deleted,
  'timestamp': 1000,
};

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

bool _enabled(WidgetTester tester, String key) {
  final w = tester.widget(find.byKey(ValueKey(key)));
  if (w is ButtonStyleButton) return w.onPressed != null;
  throw StateError('not a button: $key');
}

void main() {
  group('Waypoint model', () {
    test('reads a waypoint event', () {
      final w = Waypoint.fromJson(_wp())!;
      expect(w.id, 0x1a2b);
      expect(w.author, 'ana@test');
      expect(w.latitude, closeTo(45.2671234, 1e-9));
      expect(w.longitude, closeTo(19.8330567, 1e-9));
      expect(w.name, 'Код моста');
      expect(w.note, 'Ponesi vodu; ima mesta');
      expect(w.icon, 'f');
      expect(w.ageSeconds, 4);
      expect(w.key, 'ana@test/6699');
      expect(w.isDirect, isFalse);
      expect(w.isChannel, isFalse);
    });

    test('knows direct and channel points', () {
      expect(Waypoint.fromJson(_wp(to: 'mika@test'))!.isDirect, isTrue);
      final c = Waypoint.fromJson(_wp(to: '#planina'))!;
      expect(c.isChannel, isTrue);
      expect(c.isDirect, isFalse);
    });

    test('refuses broken events', () {
      expect(Waypoint.fromJson({..._wp(), 'id': 0}), isNull);
      expect(Waypoint.fromJson({..._wp(), 'id': 70000}), isNull);
      expect(Waypoint.fromJson({..._wp(), 'id': 'x'}), isNull);
      expect(Waypoint.fromJson({..._wp(), 'lat': 91}), isNull);
      expect(Waypoint.fromJson({..._wp(), 'lon': -181}), isNull);
      expect(Waypoint.fromJson({..._wp(), 'lat': null}), isNull);
      expect(Waypoint.fromJson({..._wp(), 'author': 'noat'}), isNull);
      expect(Waypoint.fromJson({..._wp(), 'name': ''}), isNull);
    });

    test('an unknown icon becomes none', () {
      expect(Waypoint.fromJson(_wp(icon: 'AB'))!.icon, '-');
      expect(Waypoint.fromJson({..._wp(), 'icon': null})!.icon, '-');
    });

    test('expiry', () {
      final w = Waypoint.fromJson(_wp(expires: 1800000000))!;
      expect(w.expiredAt(0), isFalse, reason: 'unknown time never expires a point');
      expect(w.expiredAt(1799999999), isFalse);
      expect(w.expiredAt(1800000000), isTrue);
      expect(Waypoint.fromJson(_wp())!.expiredAt(2000000000), isFalse);
    });

    test('checks names like the firmware', () {
      expect(Waypoint.nameProblem('Kod mosta'), isNull);
      expect(Waypoint.nameProblem('  '), WaypointProblem.noName);
      expect(Waypoint.nameProblem('a' * 30), isNull);
      expect(Waypoint.nameProblem('a' * 31), WaypointProblem.nameTooLong);
      // 15 Cyrillic letters are 30 bytes, 16 are too many
      expect(Waypoint.nameProblem('ж' * 15), isNull);
      expect(Waypoint.nameProblem('ж' * 16), WaypointProblem.nameTooLong);
      expect(Waypoint.nameProblem('a;b'), WaypointProblem.semicolon);
      expect(Waypoint.nameProblem('a\tb'), WaypointProblem.controlCharacter);
      expect(Waypoint.nameProblem('a\x7fb'), WaypointProblem.controlCharacter);
    });

    test('checks notes like the firmware', () {
      expect(Waypoint.noteProblem(''), isNull);
      expect(Waypoint.noteProblem('voda; hrana'), isNull, reason: 'the note is the last field');
      expect(Waypoint.noteProblem('o' * 100), isNull);
      expect(Waypoint.noteProblem('o' * 101), WaypointProblem.noteTooLong);
      expect(Waypoint.noteProblem('red\nred'), WaypointProblem.controlCharacter);
    });

    test('checks positions like the firmware', () {
      expect(Waypoint.positionProblem(45, 19), isNull);
      expect(Waypoint.positionProblem(-90, 180), isNull);
      expect(Waypoint.positionProblem(0, 19), isNull);
      expect(Waypoint.positionProblem(0, 0), WaypointProblem.badPosition);
      expect(Waypoint.positionProblem(90.1, 0), WaypointProblem.badPosition);
      expect(Waypoint.positionProblem(1, -180.5), WaypointProblem.badPosition);
      expect(Waypoint.positionProblem(double.nan, 1), WaypointProblem.badPosition);
    });
  });

  group('WaypointBook', () {
    test('loads the node list and skips broken entries', () {
      final book = WaypointBook()
        ..replaceFrom({
          'waypoints': [
            _wp(name: 'Zeta'),
            _wp(id: 2, name: 'alfa'),
            {'id': 3},
            'junk',
          ],
          'max': 32,
        });
      expect(book.length, 2);
      expect(book.all.map((w) => w.name), ['alfa', 'Zeta'], reason: 'sorted by name, any case');
      book.replaceFrom({'waypoints': 'x'});
      expect(book.isEmpty, isTrue);
    });

    test('a new point from someone else is worth a notice, once', () {
      final book = WaypointBook();
      expect(book.apply(_wp(), ownAddress: 'me@test'), isNotNull);
      expect(book.apply(_wp(lat: 45.3), ownAddress: 'me@test'), isNull, reason: 'moved, not new');
      expect(book.length, 1);
      expect(book.all.single.latitude, 45.3);
      expect(
        book.apply(_wp(id: 9, author: 'me@test'), ownAddress: 'me@test'),
        isNull,
        reason: 'own point',
      );
      expect(book.mine('me@test').single.id, 9);
    });

    test('a deleted event removes the point', () {
      final book = WaypointBook()..apply(_wp());
      expect(book.apply(_wp(deleted: true)), isNull);
      expect(book.isEmpty, isTrue);
      // Deleting one we never had is harmless
      book.apply(_wp(id: 5, deleted: true));
      expect(book.isEmpty, isTrue);
    });

    test('the same id from two authors are two points', () {
      final book = WaypointBook()
        ..apply(_wp(author: 'ana@test'))
        ..apply(_wp(author: 'mika@test'));
      expect(book.length, 2);
    });

    test('drops expired points', () {
      final book = WaypointBook()
        ..apply(_wp(id: 1, expires: 1800000000))
        ..apply(_wp(id: 2));
      book.dropExpired(0);
      expect(book.length, 2);
      book.dropExpired(1800000001);
      expect(book.all.single.id, 2);
    });
  });

  group('Neighbour info', () {
    final event = {
      'type': 'neighbours',
      'from': 'mika@test',
      'backbone': true,
      'neighbours': [
        {'address': 'ana@test', 'snr': 7.5, 'rssi': -80, 'ageMin': 0},
        {'address': 'zora@test', 'snr': -9.2, 'rssi': -118, 'ageMin': 31},
        {'address': 'broken'},
        {'snr': 1},
      ],
      'timestamp': 1,
    };

    test('reads a neighbours event', () {
      final r = NeighbourReport.fromJson(event)!;
      expect(r.from, 'mika@test');
      expect(r.backbone, isTrue);
      expect(r.neighbours.length, 2);
      expect(r.neighbours.first.snr, 7.5);
      expect(r.neighbours.first.quality, 2);
      expect(r.neighbours[1].ageMinutes, 31);
      expect(r.neighbours[1].quality, 0);
      expect(NeighbourReport.fromJson({...event, 'from': 'x'}), isNull);
      expect(NeighbourReport.fromJson({...event, 'neighbours': 'x'})!.neighbours, isEmpty);
    });

    test('link quality thresholds', () {
      expect(const NeighbourLink(address: 'a@b', snr: 5, rssi: -90).quality, 2);
      expect(const NeighbourLink(address: 'a@b', snr: 4.9, rssi: -90).quality, 1);
      expect(const NeighbourLink(address: 'a@b', snr: -5, rssi: -90).quality, 1);
      expect(const NeighbourLink(address: 'a@b', snr: -5.1, rssi: -90).quality, 0);
    });

    test('one line per pair, the better direction wins', () {
      final mika = NeighbourReport.fromJson(event)!;
      final ana = NeighbourReport.fromJson({
        'from': 'ana@test',
        'neighbours': [
          {'address': 'mika@test', 'snr': 9.0, 'rssi': -70},
          {'address': 'ana@test', 'snr': 99, 'rssi': -1},
        ],
      })!;
      final lines = meshLines([mika, ana]);
      expect(lines.length, 2, reason: 'ana-mika once, mika-zora; never a node to itself');
      final am = lines.firstWhere((l) => l.a == 'ana@test' && l.b == 'mika@test');
      expect(am.snr, 9.0);
      expect(lines.any((l) => l.a == 'mika@test' && l.b == 'zora@test' && l.quality == 0), isTrue);
      expect(meshLines([]), isEmpty);
    });

    test('reads the node own state', () {
      final s = NeighbourInfoState.fromJson({
        'backbone': false,
        'neighbours': [
          {'address': 'mika@test', 'snr': 3.25, 'rssi': -90, 'ageMin': 2},
        ],
        'on': false,
        'answered': 4,
        'refused': 1,
      }, ownAddress: 'ana@test')!;
      expect(s.on, isFalse);
      expect(s.answered, 4);
      expect(s.refused, 1);
      expect(s.own.from, 'ana@test');
      expect(s.own.neighbours.single.address, 'mika@test');
      // Before the status is known the own report still has a name
      expect(NeighbourInfoState.fromJson({'on': true}, ownAddress: '')!.on, isTrue);
    });
  });

  group('WaypointForm', () {
    testWidgets('shares a place to svet', (tester) async {
      final saved = <WaypointDraft>[];
      await tester.pumpWidget(_app(WaypointForm(latitude: 45.25, longitude: 19.85, onSave: saved.add)));
      expect(find.text('45.25000, 19.85000'), findsOneWidget);
      expect(_enabled(tester, 'waypoint-save'), isFalse, reason: 'no name yet');
      await tester.enterText(find.byKey(const ValueKey('waypoint-name')), '  Kod mosta  ');
      await tester.enterText(find.byKey(const ValueKey('waypoint-note')), 'voda; hrana');
      await tester.pump();
      expect(_enabled(tester, 'waypoint-save'), isTrue);
      await _tap(tester, find.byKey(const ValueKey('waypoint-save')));
      expect(saved.single.name, 'Kod mosta');
      expect(saved.single.note, 'voda; hrana');
      expect(saved.single.to, '');
    });

    testWidgets('a bad name shows why and blocks sharing', (tester) async {
      await tester.pumpWidget(_app(WaypointForm(latitude: 45, longitude: 19, onSave: (_) {})));
      await tester.enterText(find.byKey(const ValueKey('waypoint-name')), 'a;b');
      await tester.pump();
      expect(find.text('The name cannot hold ;'), findsOneWidget);
      expect(_enabled(tester, 'waypoint-save'), isFalse);
      await tester.enterText(find.byKey(const ValueKey('waypoint-name')), 'ж' * 16);
      await tester.pump();
      expect(find.text('Name longer than 30 bytes'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('waypoint-name')), 'ж' * 15);
      await tester.pump();
      expect(find.text('0 bytes left'), findsOneWidget);
      expect(_enabled(tester, 'waypoint-save'), isTrue);
    });

    testWidgets('a long note blocks sharing', (tester) async {
      await tester.pumpWidget(_app(WaypointForm(latitude: 45, longitude: 19, onSave: (_) {})));
      await tester.enterText(find.byKey(const ValueKey('waypoint-name')), 'x');
      await tester.enterText(find.byKey(const ValueKey('waypoint-note')), 'o' * 101);
      await tester.pump();
      expect(find.text('Note longer than 100 bytes'), findsOneWidget);
      expect(_enabled(tester, 'waypoint-save'), isFalse);
    });

    testWidgets('position 0, 0 cannot be shared', (tester) async {
      await tester.pumpWidget(_app(WaypointForm(latitude: 0, longitude: 0, onSave: (_) {})));
      await tester.enterText(find.byKey(const ValueKey('waypoint-name')), 'x');
      await tester.pump();
      expect(find.text('Not a usable position'), findsOneWidget);
      expect(_enabled(tester, 'waypoint-save'), isFalse);
    });

    testWidgets('only to one node needs an address', (tester) async {
      final saved = <WaypointDraft>[];
      await tester.pumpWidget(_app(WaypointForm(latitude: 45, longitude: 19, onSave: saved.add)));
      await tester.enterText(find.byKey(const ValueKey('waypoint-name')), 'Tajno mesto');
      await _tap(tester, find.byKey(const ValueKey('waypoint-direct')));
      expect(_enabled(tester, 'waypoint-save'), isFalse);
      await tester.enterText(find.byKey(const ValueKey('waypoint-to')), 'mika');
      await tester.pump();
      expect(find.text('Use name@subdomain'), findsOneWidget);
      expect(_enabled(tester, 'waypoint-save'), isFalse);
      await tester.enterText(find.byKey(const ValueKey('waypoint-to')), 'mika@test');
      await tester.pump();
      await _tap(tester, find.byKey(const ValueKey('waypoint-save')));
      expect(saved.single.to, 'mika@test');
    });

    testWidgets('moving keeps the name and cannot change who gets it', (tester) async {
      final w = Waypoint.fromJson(_wp(to: 'mika@test'))!;
      final saved = <WaypointDraft>[];
      await tester.pumpWidget(_app(WaypointForm(latitude: 45.3, longitude: 19.9, editing: w, onSave: saved.add)));
      expect(find.text('Move the waypoint here'), findsOneWidget);
      expect(find.text('Код моста'), findsOneWidget);
      final to = tester.widget<TextField>(find.byKey(const ValueKey('waypoint-to')));
      expect(to.enabled, isFalse);
      await _tap(tester, find.byKey(const ValueKey('waypoint-save')));
      expect(saved.single.name, 'Код моста');
    });

    testWidgets('speaks Serbian', (tester) async {
      await tester.pumpWidget(
        _app(WaypointForm(latitude: 45, longitude: 19, onSave: (_) {}), locale: const Locale('sr')),
      );
      expect(find.text('Подели ово место'), findsOneWidget);
      expect(find.text('Подели'), findsOneWidget);
    });
  });

  group('WaypointDetails', () {
    testWidgets('own point can be moved and deleted', (tester) async {
      var deleted = 0;
      var moved = 0;
      await tester.pumpWidget(
        _app(
          WaypointDetails(
            waypoint: Waypoint.fromJson(_wp(author: 'me@test'))!,
            mine: true,
            onDelete: () => deleted++,
            onMove: () => moved++,
          ),
        ),
      );
      expect(find.text('Shared by you'), findsOneWidget);
      expect(find.text('Sent to svet'), findsOneWidget);
      expect(find.text('Ponesi vodu; ima mesta'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('waypoint-delete')));
      await _tap(tester, find.byKey(const ValueKey('waypoint-move')));
      expect(deleted, 1);
      expect(moved, 1);
    });

    testWidgets('someone else point has no buttons', (tester) async {
      await tester.pumpWidget(
        _app(WaypointDetails(waypoint: Waypoint.fromJson(_wp(to: '#planina', expires: 1800000000))!, mine: false)),
      );
      expect(find.text('Shared by ana@test'), findsOneWidget);
      expect(find.text('Sent on channel planina'), findsOneWidget);
      expect(find.textContaining('Shown until'), findsOneWidget);
      expect(find.byKey(const ValueKey('waypoint-delete')), findsNothing);
    });

    testWidgets('a direct point says to whom', (tester) async {
      await tester.pumpWidget(_app(WaypointDetails(waypoint: Waypoint.fromJson(_wp(to: 'me@test'))!, mine: false)));
      expect(find.text('Sent only to me@test'), findsOneWidget);
    });
  });

  group('NeighbourReportView', () {
    testWidgets('lists neighbours best first', (tester) async {
      final r = NeighbourReport.fromJson({
        'from': 'mika@test',
        'neighbours': [
          {'address': 'weak@test', 'snr': -9.5, 'rssi': -118, 'ageMin': 31},
          {'address': 'ana@test', 'snr': 7.5, 'rssi': -80, 'ageMin': 0},
        ],
      })!;
      await tester.pumpWidget(_app(NeighbourReportView(report: r)));
      expect(find.text('Nodes mika@test hears directly'), findsOneWidget);
      final ana = tester.getTopLeft(find.text('ana@test'));
      final weak = tester.getTopLeft(find.text('weak@test'));
      expect(ana.dy, lessThan(weak.dy));
      expect(find.text('SNR 7.5 dB · -80 dBm · 0 min ago'), findsOneWidget);
    });

    testWidgets('says so when it hears nobody', (tester) async {
      final r = NeighbourReport.fromJson({'from': 'mika@test', 'neighbours': []})!;
      await tester.pumpWidget(_app(NeighbourReportView(report: r)));
      expect(find.text('mika@test hears no other node directly'), findsOneWidget);
    });
  });

  group('NeighbourInfoTile', () {
    NeighbourInfoState state(bool on) => NeighbourInfoState.fromJson({
      'neighbours': [
        {'address': 'mika@test', 'snr': 3, 'rssi': -90},
      ],
      'on': on,
      'answered': 2,
      'refused': 1,
    }, ownAddress: 'ana@test')!;

    testWidgets('loads, then switches answering off', (tester) async {
      final calls = <bool?>[];
      var current = true;
      await tester.pumpWidget(
        _app(
          NeighbourInfoTile(
            load: ({bool? on}) async {
              calls.add(on);
              if (on != null) current = on;
              return state(current);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(calls, [null]);
      expect(find.text('Hears 1 nodes directly · answered 2, refused 1'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('neighbour-info-switch')));
      await tester.pumpAndSettle();
      expect(calls, [null, false]);
      expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('neighbour-info-switch'))).value, isFalse);
    });

    testWidgets('shows nothing on older firmware', (tester) async {
      await tester.pumpWidget(_app(NeighbourInfoTile(load: ({bool? on}) async => null)));
      await tester.pumpAndSettle();
      expect(find.byType(SwitchListTile), findsNothing);
    });
  });
}
