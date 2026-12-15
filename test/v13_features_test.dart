import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/known_node.dart';
import 'package:realmesh_mobile/models/node_time.dart';
import 'package:realmesh_mobile/widgets/node_time_card.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

// 2026-12-15 12:00:00 UTC
const _noon = 1797336000;

// The answer to "time", as firmware 0.13.0's timeCommand builds it
Map<String, dynamic> _answer({
  bool valid = true,
  int unix = _noon,
  int tz = 60,
  String source = 'phone',
  int stratum = 1,
  int ageMin = 3,
  int fromPhone = 0,
  int fromMesh = 0,
  int refused = 0,
  int answers = 0,
  int caughtUpMin = 0,
}) => {
  'valid': valid,
  'unix': valid ? unix : 0,
  'tz': tz,
  'source': valid ? source : 'none',
  'stratum': valid ? stratum : 16,
  'ageMin': ageMin,
  'fromPhone': fromPhone,
  'fromMesh': fromMesh,
  'refused': refused,
  'answers': answers,
  'caughtUpMin': caughtUpMin,
};

final _phoneNoon = DateTime.fromMillisecondsSinceEpoch(_noon * 1000, isUtc: true);

void main() {
  group('NodeTime model', () {
    test('reads the node answer', () {
      final t = NodeTime.fromJson(_answer(fromPhone: 2, fromMesh: 1, refused: 4, answers: 5, caughtUpMin: 90));
      expect(t.valid, isTrue);
      expect(t.unix, _noon);
      expect(t.tzMinutes, 60);
      expect(t.source, NodeTimeSource.phone);
      expect(t.stratum, 1);
      expect(t.ageMinutes, 3);
      expect(t.fromPhone, 2);
      expect(t.fromMesh, 1);
      expect(t.refused, 4);
      expect(t.answers, 5);
      expect(t.caughtUpMinutes, 90);
      expect(t.utc, DateTime.utc(2026, 12, 15, 12));
    });

    test('source names from the firmware', () {
      expect(NodeTime.fromJson(_answer(source: 'mesh')).source, NodeTimeSource.mesh);
      expect(NodeTime.fromJson(_answer(source: 'cli')).source, NodeTimeSource.manual);
      expect(NodeTime.fromJson(_answer(source: 'something new')).source, NodeTimeSource.none);
    });

    test('unknown time has no date, source or stratum', () {
      final t = NodeTime.fromJson(_answer(valid: false));
      expect(t.valid, isFalse);
      expect(t.utc, isNull);
      expect(t.source, NodeTimeSource.none);
      expect(t.stratum, 16);
      expect(t.offsetFrom(_phoneNoon), isNull);
      expect(t.isOff(_phoneNoon), isTrue);
    });

    test('"valid" with no seconds is not trusted', () {
      final t = NodeTime.fromJson({'valid': true, 'unix': 0, 'source': 'phone', 'stratum': 1});
      expect(t.valid, isFalse);
      expect(t.source, NodeTimeSource.none);
      expect(t.stratum, 16);
    });

    test('empty answer reads as unknown', () {
      final t = NodeTime.fromJson({});
      expect(t.valid, isFalse);
      expect(t.tzMinutes, 0);
      expect(t.answers, 0);
    });

    test('offset from the phone', () {
      final t = NodeTime.fromJson(_answer());
      expect(t.offsetFrom(_phoneNoon), Duration.zero);
      expect(t.offsetFrom(_phoneNoon.add(const Duration(seconds: 90))), const Duration(seconds: -90));
      expect(t.isOff(_phoneNoon.add(const Duration(minutes: 2))), isFalse);
      expect(t.isOff(_phoneNoon.add(const Duration(minutes: 3))), isTrue);
      expect(t.isOff(_phoneNoon.subtract(const Duration(minutes: 3))), isTrue);
      expect(t.isOff(_phoneNoon.add(const Duration(minutes: 3)), limit: const Duration(minutes: 5)), isFalse);
    });

    test('offset compares in UTC whatever zone the phone is in', () {
      final t = NodeTime.fromJson(_answer());
      expect(t.offsetFrom(_phoneNoon.toLocal()), Duration.zero);
    });

    test('setTime arguments are UTC seconds and the phone offset', () {
      final args = NodeTime.setTimeArgs(_phoneNoon.add(const Duration(milliseconds: 999)));
      expect(args['unix'], _noon);
      expect(args['tz'], 0);
      final local = DateTime.now();
      expect(NodeTime.setTimeArgs(local)['tz'], local.timeZoneOffset.inMinutes);
      expect(NodeTime.setTimeArgs(local)['unix'], local.toUtc().millisecondsSinceEpoch ~/ 1000);
    });

    test('setTime arguments fit the firmware limits', () {
      // The node takes 2026..2100 and an offset of at most 14 hours
      final args = NodeTime.setTimeArgs(DateTime.now());
      expect(args['unix'] as int, greaterThanOrEqualTo(1767225600));
      expect((args['tz'] as int).abs(), lessThanOrEqualTo(840));
    });
  });

  group('KnownNode time', () {
    Map<String, dynamic> node([Map<String, dynamic> extra = const {}]) => {
      'address': 'mika@bg',
      'hops': 1,
      'rssi': -90,
      'snr': 5.5,
      'lastHeard': 10,
      'stationary': true,
      ...extra,
    };

    test('stratum from the announce', () {
      final n = KnownNode.fromJson(node({'stratum': 3}));
      expect(n.timeStratum, 3);
      expect(n.knowsTime, isTrue);
    });

    test('no stratum means no time', () {
      final n = KnownNode.fromJson(node());
      expect(n.timeStratum, isNull);
      expect(n.knowsTime, isFalse);
    });

    test('stratum 16 is not knowing the time', () {
      expect(KnownNode.fromJson(node({'stratum': 16})).knowsTime, isFalse);
      expect(KnownNode.fromJson(node({'stratum': 15})).knowsTime, isTrue);
    });
  });

  group('NodeTimeCard', () {
    testWidgets('older firmware: says so, no button', (tester) async {
      await tester.pumpWidget(_app(NodeTimeCard(time: null, now: _phoneNoon, onSetFromPhone: () {})));
      expect(find.byKey(const Key('time-unsupported')), findsOneWidget);
      expect(find.byKey(const Key('time-set-phone')), findsNothing);
      expect(find.byKey(const Key('time-value')), findsNothing);
    });

    testWidgets('unknown time: says so and offers the phone', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        _app(
          NodeTimeCard(
            time: NodeTime.fromJson(_answer(valid: false)),
            now: _phoneNoon,
            onSetFromPhone: () => pressed++,
          ),
        ),
      );
      expect(find.byKey(const Key('time-unknown')), findsOneWidget);
      expect(find.byKey(const Key('time-value')), findsNothing);
      expect(find.byKey(const Key('time-off')), findsNothing);
      await tester.tap(find.byKey(const Key('time-set-phone')));
      expect(pressed, 1);
    });

    testWidgets('known time: local time, source and stratum', (tester) async {
      await tester.pumpWidget(
        _app(
          NodeTimeCard(
            time: NodeTime.fromJson(_answer(source: 'mesh', stratum: 3, ageMin: 7)),
            now: _phoneNoon,
          ),
        ),
      );
      final expected = DateFormat('yyyy-MM-dd HH:mm').format(_phoneNoon.toLocal());
      expect(find.text(expected), findsOneWidget);
      expect(find.textContaining('mesh'), findsOneWidget);
      expect(find.textContaining('stratum 3'), findsOneWidget);
      expect(find.textContaining('7 min ago'), findsOneWidget);
      expect(find.byKey(const Key('time-off')), findsNothing);
    });

    testWidgets('a node far from the phone is flagged', (tester) async {
      await tester.pumpWidget(
        _app(NodeTimeCard(time: NodeTime.fromJson(_answer()), now: _phoneNoon.add(const Duration(minutes: 47)))),
      );
      expect(find.byKey(const Key('time-off')), findsOneWidget);
      expect(find.textContaining('47 min'), findsOneWidget);
    });

    testWidgets('counters and catch-up only when there is something to show', (tester) async {
      await tester.pumpWidget(_app(NodeTimeCard(time: NodeTime.fromJson(_answer()), now: _phoneNoon)));
      expect(find.byKey(const Key('time-counters')), findsNothing);
      expect(find.byKey(const Key('time-caught-up')), findsNothing);

      await tester.pumpWidget(
        _app(
          NodeTimeCard(
            time: NodeTime.fromJson(_answer(fromPhone: 2, refused: 1, answers: 4, caughtUpMin: 125)),
            now: _phoneNoon,
          ),
        ),
      );
      expect(find.textContaining('from phone 2'), findsOneWidget);
      expect(find.textContaining('refused 1'), findsOneWidget);
      expect(find.textContaining('answered 4'), findsOneWidget);
      expect(find.textContaining('125 min'), findsOneWidget);
    });

    testWidgets('busy disables the button', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        _app(
          NodeTimeCard(
            time: NodeTime.fromJson(_answer()),
            now: _phoneNoon,
            busy: true,
            onSetFromPhone: () => pressed++,
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('time-set-phone')));
      expect(pressed, 0);
    });

    testWidgets('Serbian', (tester) async {
      await tester.pumpWidget(
        _app(
          NodeTimeCard(time: NodeTime.fromJson(_answer(valid: false)), now: _phoneNoon, onSetFromPhone: () {}),
          locale: const Locale('sr'),
        ),
      );
      expect(find.text('Време чвора'), findsOneWidget);
      expect(find.text('Чвор још не зна време'), findsOneWidget);
      expect(find.text('Подеси са телефона'), findsOneWidget);
    });
  });
}
