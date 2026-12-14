import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/admin_answer.dart';
import 'package:realmesh_mobile/models/network_stats.dart';
import 'package:realmesh_mobile/models/node_status.dart';
import 'package:realmesh_mobile/models/probe_result.dart';
import 'package:realmesh_mobile/models/static_route.dart';
import 'package:realmesh_mobile/models/trace_result.dart';
import 'package:realmesh_mobile/models/node_settings.dart';
import 'package:realmesh_mobile/widgets/name_taken_card.dart';
import 'package:realmesh_mobile/widgets/network_stats_view.dart';
import 'package:realmesh_mobile/widgets/probe_results_view.dart';
import 'package:realmesh_mobile/widgets/static_routes_card.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

// The "probe" event exactly as the firmware's notifyProbe builds it
final _probeEvent = <String, dynamic>{
  'type': 'probe',
  'timestamp': 1234,
  'nodes': [
    {'address': 'mika@zemun', 'rssiThere': -112, 'snrThere': -12.5, 'rssiHere': -110, 'snrHere': -11.0, 'backbone': false},
    {'address': 'kula@zemun', 'rssiThere': -80, 'snrThere': 8.25, 'rssiHere': -84, 'snrHere': 6.5, 'backbone': true},
    {'address': 'deki@zemun', 'rssiThere': -100, 'snrThere': -2.0, 'rssiHere': -95, 'snrHere': 5.5},
  ],
};

void main() {
  group('ProbeResult', () {
    test('parses the event and puts the best link first', () {
      final r = ProbeResult.fromJson(_probeEvent);
      expect(r.nodes.map((n) => n.address), ['kula@zemun', 'deki@zemun', 'mika@zemun']);
      expect(r.backboneCount, 1);
      final kula = r.nodes.first;
      expect(kula.backbone, isTrue);
      expect(kula.rssiThere, -80);
      expect(kula.snrHere, 6.5);
      expect(kula.quality, LinkQuality.good);
    });

    test('the weaker direction decides the quality', () {
      final r = ProbeResult.fromJson(_probeEvent);
      final deki = r.nodes[1];
      expect(deki.weakerSnr, -2.0);
      expect(deki.quality, LinkQuality.fair);
      expect(deki.lopsided, isTrue); // 7.5 dB apart
      expect(r.nodes[2].quality, LinkQuality.weak);
      expect(r.nodes[2].lopsided, isFalse);
    });

    test('an empty or broken event gives no nodes', () {
      expect(ProbeResult.fromJson({'type': 'probe'}).empty, isTrue);
      expect(ProbeResult.fromJson({'nodes': 'x'}).empty, isTrue);
      expect(ProbeResult.fromJson({'nodes': [1, 'a', null]}).empty, isTrue);
      final odd = ProbeResult.fromJson({'nodes': [{}]});
      expect(odd.nodes.single.address, '?');
      expect(odd.nodes.single.backbone, isFalse);
    });

    test('quality edges', () {
      ProbeNode n(double a, double b) =>
          ProbeNode(address: 'a@b', rssiThere: 0, snrThere: a, rssiHere: 0, snrHere: b);
      expect(n(0, 0).quality, LinkQuality.good);
      expect(n(-0.25, 3).quality, LinkQuality.fair);
      expect(n(-10, -10).quality, LinkQuality.fair);
      expect(n(-10.25, 0).quality, LinkQuality.weak);
      expect(n(0, 6).lopsided, isFalse);
      expect(n(0, 6.25).lopsided, isTrue);
    });
  });

  test('malformed lists from the node do not crash the parsers', () {
    final t = TraceResult.fromJson({'id': 1, 'success': true, 'forward': 'x', 'back': 3});
    expect(t.forward, isEmpty);
    expect(t.back, isEmpty);
    expect(() => NodeSettings.fromJson({'profiles': 'long', 'regions': 7}), returnsNormally);
  });

  group('StaticRoute', () {
    test('validates patterns like the firmware', () {
      for (final ok in ['*', '@zemun', 'kula@zemun', ' KULA@Zemun ']) {
        expect(StaticRoute.validPattern(ok), isTrue, reason: ok);
      }
      for (final bad in ['', '@', 'kula', 'kula@', '@a@b', 'a b@c', 'a;b@c', 'a>b@c', '**', 'a*@b', '"a"@b', 'a,b@c', '${'x' * 38}@ab']) {
        expect(StaticRoute.validPattern(bad), isFalse, reason: bad);
      }
    });

    test('the neighbour must be a full address', () {
      expect(StaticRoute.validAddress('kula@divcibare'), isTrue);
      expect(StaticRoute.validAddress('*'), isFalse);
      expect(StaticRoute.validAddress('@divcibare'), isFalse);
      expect(StaticRoute.validAddress('kula'), isFalse);
      expect(StaticRoute.validAddress('a@b@c'), isFalse);
    });

    test('picks the most specific route', () {
      const routes = [
        StaticRoute(pattern: '*', via: 'kula@divcibare'),
        StaticRoute(pattern: '@zemun', via: 'toranj@zemun'),
        StaticRoute(pattern: 'mika@zemun', via: 'deki@zemun'),
      ];
      expect(StaticRoute.pick(routes, 'mika@zemun')!.via, 'deki@zemun');
      expect(StaticRoute.pick(routes, 'MIKA@Zemun')!.via, 'deki@zemun');
      expect(StaticRoute.pick(routes, 'pera@zemun')!.via, 'toranj@zemun');
      expect(StaticRoute.pick(routes, 'pera@novisad')!.via, 'kula@divcibare');
      expect(StaticRoute.pick(routes.sublist(1), 'pera@novisad'), isNull);
      expect(StaticRoute.pick(const [], 'a@b'), isNull);
    });

    test('scope and list parsing', () {
      final list = StaticRoute.listFromJson({
        'routes': [
          {'pattern': '*', 'via': 'kula@divcibare'},
          {'pattern': '@zemun', 'via': 'toranj@zemun'},
          {'pattern': 'mika@zemun', 'via': 'deki@zemun'},
          'junk',
        ],
        'max': 8,
        'used': 3,
      });
      expect(list.map((r) => r.scope), [RouteScope.everything, RouteScope.subdomain, RouteScope.node]);
      expect(list[1].subdomain, 'zemun');
      expect(list[0].subdomain, '');
      expect(StaticRoute.listFromJson(null), isEmpty);
      expect(StaticRoute.listFromJson({'routes': 5}), isEmpty);
    });
  });

  group('NodeStatus name taken', () {
    test('reads nameTaken and probeRunning', () {
      final s = NodeStatus.fromJson({
        'address': 'mika@zemun',
        'nameTaken': {'holder': 'a1b2c3d4e5f60718', 'heardMinutesAgo': 90, 'toldBy': 'kula@zemun'},
        'probeRunning': true,
      });
      expect(s.nameTaken, isNotNull);
      expect(s.nameTaken!.holder, 'a1b2c3d4e5f60718');
      expect(s.nameTaken!.toldBy, 'kula@zemun');
      expect(s.nameTaken!.freeInHours, 71); // 72 h minus 1.5 h, rounded up
      expect(s.probeRunning, isTrue);
    });

    test('older firmware has neither', () {
      final s = NodeStatus.fromJson({'address': 'mika@zemun'});
      expect(s.nameTaken, isNull);
      expect(s.probeRunning, isFalse);
    });

    test('the name frees up after 72 h of silence', () {
      expect(const NameTaken(holder: '', heardMinutesAgo: 0, toldBy: '').freeInHours, 72);
      expect(const NameTaken(holder: '', heardMinutesAgo: 72 * 60 - 1, toldBy: '').freeInHours, 1);
      expect(const NameTaken(holder: '', heardMinutesAgo: 72 * 60, toldBy: '').freeInHours, 0);
      expect(const NameTaken(holder: '', heardMinutesAgo: 99999, toldBy: '').freeInHours, 0);
    });
  });

  group('stats and admin answers', () {
    test('new counters', () {
      final s = NetworkStats.fromJson({'staticRouted': 4, 'nameConflicts': 2});
      expect(s.staticRouted, 4);
      expect(s.nameConflicts, 2);
      expect(NetworkStats.fromJson({}).staticRouted, 0);
    });

    test('"heard" and "routes" answers read well', () {
      final heard = AdminAnswer(reply: {
        'c': 'heard',
        'run': false,
        'n': [
          ['kula@zemun', 8, 7],
          ['mika@zemun', -12, -11],
        ],
      });
      final fields = Map.fromEntries(heard.fields);
      expect(fields['n'], 'kula@zemun (8/7 dB)\nmika@zemun (-12/-11 dB)');
      expect(fields['run'], 'false');
      final routes = AdminAnswer(reply: {
        'c': 'routes',
        'r': ['*>kula@divcibare'],
        'used': 2,
      });
      expect(Map.fromEntries(routes.fields)['r'], '* → kula@divcibare');
      expect(Map.fromEntries(AdminAnswer(reply: {'c': 'heard', 'n': []}).fields)['n'], '—');
      final probe = AdminAnswer(reply: {'c': 'probe', 'ok': true, 's': 168});
      expect(probe.ok, isTrue);
      expect(Map.fromEntries(probe.fields)['s'], '168 s');
      expect(AdminAnswer(reply: {'c': 'probe', 'ok': false, 'err': 'too soon'}).refused, 'too soon');
    });
  });

  group('widgets', () {
    testWidgets('probe results list each neighbour with both directions', (tester) async {
      await tester.pumpWidget(_app(ProbeResultsView(result: ProbeResult.fromJson(_probeEvent), onAsk: () {})));
      expect(find.text('Who hears me?'), findsOneWidget);
      expect(find.text('3 heard this node, 1 of them backbone'), findsOneWidget);
      expect(find.text('kula@zemun'), findsOneWidget);
      expect(find.textContaining('Hears us: -80 dBm, SNR 8.3 dB'), findsOneWidget);
      expect(find.textContaining('We hear it: -95 dBm, SNR 5.5 dB'), findsOneWidget);
      expect(find.textContaining('One way is much weaker'), findsOneWidget);
      expect(find.text('good'), findsOneWidget);
      expect(find.text('fair'), findsOneWidget);
      expect(find.text('weak'), findsOneWidget);
      expect(find.byIcon(Icons.cell_tower), findsOneWidget);
      expect(find.text('Ask again'), findsOneWidget);
    });

    testWidgets('probe states: none yet, running, nobody', (tester) async {
      var asked = 0;
      await tester.pumpWidget(_app(ProbeResultsView(onAsk: () => asked++)));
      expect(find.text('Not asked yet.'), findsOneWidget);
      await tester.tap(find.text('Ask'));
      expect(asked, 1);

      await tester.pumpWidget(_app(const ProbeResultsView(running: true)));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Waiting for the answers…'), findsOneWidget);
      expect(find.text('Ask'), findsNothing);

      await tester.pumpWidget(_app(ProbeResultsView(result: ProbeResult.fromJson(const {'nodes': []}))));
      expect(find.textContaining('Nobody answered'), findsOneWidget);
    });

    testWidgets('probe sheet in Serbian', (tester) async {
      await tester.pumpWidget(_app(ProbeResultsView(result: ProbeResult.fromJson(_probeEvent)), locale: const Locale('sr')));
      expect(find.text('Ко ме чује?'), findsOneWidget);
      expect(find.text('Чује га 3, од тога магистралних 1'), findsOneWidget);
      expect(find.text('добро'), findsOneWidget);
    });

    testWidgets('name taken card explains and offers a rename', (tester) async {
      var renamed = false;
      await tester.pumpWidget(_app(NameTakenCard(
        address: 'mika@zemun',
        info: const NameTaken(holder: 'aa', heardMinutesAgo: 60, toldBy: 'kula@zemun'),
        onRename: () => renamed = true,
      )));
      expect(find.text('The name mika@zemun is taken'), findsOneWidget);
      expect(find.textContaining('Only SOS can be sent'), findsOneWidget);
      expect(find.text('Reported by kula@zemun'), findsOneWidget);
      expect(find.textContaining('about 71 h'), findsOneWidget);
      await tester.tap(find.text('Change name'));
      expect(renamed, isTrue);
    });

    testWidgets('name taken card without a free-up time', (tester) async {
      await tester.pumpWidget(_app(
        const NameTakenCard(address: 'mika@zemun', info: NameTaken(holder: 'aa', heardMinutesAgo: 5000, toldBy: '')),
        locale: const Locale('sr'),
      ));
      expect(find.text('Име mika@zemun је заузето'), findsOneWidget);
      expect(find.textContaining('ослобађа'), findsNothing);
      expect(find.textContaining('Јавио'), findsNothing);
      expect(find.text('Промени име'), findsNothing);
    });

    testWidgets('static routes card lists, removes and adds', (tester) async {
      final removed = <String>[];
      var added = 0;
      await tester.pumpWidget(_app(StaticRoutesCard(
        routes: const [
          StaticRoute(pattern: '*', via: 'kula@divcibare'),
          StaticRoute(pattern: '@zemun', via: 'toranj@zemun'),
          StaticRoute(pattern: 'mika@zemun', via: 'deki@zemun'),
        ],
        used: 5,
        onRemove: removed.add,
        onAdd: () => added++,
      )));
      expect(find.text('Everything else'), findsOneWidget);
      expect(find.text('Everyone in @zemun'), findsOneWidget);
      expect(find.text('mika@zemun'), findsOneWidget);
      expect(find.text('via kula@divcibare'), findsOneWidget);
      expect(find.text('5 messages sent this way since the node started'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove route').at(1));
      expect(removed, ['@zemun']);
      await tester.tap(find.text('Add route'));
      expect(added, 1);
    });

    testWidgets('no add button once the node is full', (tester) async {
      await tester.pumpWidget(_app(StaticRoutesCard(
        routes: List.generate(8, (i) => StaticRoute(pattern: 'n$i@x', via: 'a@b')),
        onRemove: (_) {},
        onAdd: () {},
      )));
      expect(find.text('Add route'), findsNothing);
      await tester.pumpWidget(_app(StaticRoutesCard(routes: const [], onRemove: (_) {}, onAdd: () {})));
      expect(find.text('No static routes.'), findsOneWidget);
      expect(find.text('Add route'), findsOneWidget);
    });

    testWidgets('add route dialog checks input and offers neighbours', (tester) async {
      (String, String)? result;
      await tester.pumpWidget(_app(Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await askStaticRoute(context, neighbours: ['kula@divcibare', 'mika@zemun']),
          child: const Text('open'),
        ),
      )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      FilledButton save() => tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'));
      expect(save().onPressed, isNull); // no neighbour yet
      await tester.tap(find.widgetWithText(ActionChip, 'kula@divcibare'));
      await tester.pump();
      expect(save().onPressed, isNotNull);
      await tester.enterText(find.byKey(const Key('routePattern')), 'zemun');
      await tester.pump();
      expect(save().onPressed, isNull); // not a valid pattern
      await tester.enterText(find.byKey(const Key('routePattern')), ' @Zemun ');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(result, ('@zemun', 'kula@divcibare'));
    });

    testWidgets('stats sheet shows the new counters only when used', (tester) async {
      await tester.pumpWidget(_app(const NetworkStatsView(stats: NetworkStats(staticRouted: 3, nameConflicts: 1))));
      expect(find.text('Sent by static route'), findsOneWidget);
      expect(find.text('Told their name is taken'), findsOneWidget);
      await tester.pumpWidget(_app(const NetworkStatsView(stats: NetworkStats())));
      expect(find.text('Sent by static route'), findsNothing);
    });
  });
}
