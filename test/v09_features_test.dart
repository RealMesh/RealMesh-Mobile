import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/mesh_message.dart';
import 'package:realmesh_mobile/models/network_stats.dart';
import 'package:realmesh_mobile/models/node_priorities.dart';
import 'package:realmesh_mobile/models/route_back.dart';
import 'package:realmesh_mobile/screens/priorities_screen.dart';
import 'package:realmesh_mobile/services/notification_service.dart';
import 'package:realmesh_mobile/widgets/network_stats_view.dart';
import 'package:realmesh_mobile/widgets/route_back_banner.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

// The answer to "priorities" as firmware 0.9.0's prioritiesCommand builds it
Map<String, dynamic> _answer({int public = 64, int direct = 128, int cap = 128, int capped = 0}) => {
      'public': public,
      'channel': 64,
      'direct': direct,
      'announce': 32,
      'globalCap': cap,
      'default': public == 64 && direct == 128 && cap == 128,
      'important': 200,
      'min': 1,
      'max': 199,
      'directMin': 64,
      'capMin': 64,
      'capMax': 254,
      'capped': capped,
    };

MeshMessage _out(String to, MessageStatus status, {int id = 1, int minute = 0, bool public = false, String? channel}) =>
    MeshMessage(
      id: id,
      from: 'mika@zemun',
      to: to,
      text: 'poruka $id',
      isPublic: public,
      isOutgoing: true,
      channel: channel,
      timestamp: DateTime(2026, 12, 15, 10, minute),
      status: status,
    );

void main() {
  group('NodePriorities', () {
    test('reads the node answer', () {
      final p = NodePriorities.fromJson(_answer(public: 90, direct: 160, cap: 100, capped: 7));
      expect(p.publicMsg, 90);
      expect(p.channel, 64);
      expect(p.direct, 160);
      expect(p.announce, 32);
      expect(p.globalCap, 100);
      expect(p.capped, 7);
      expect(p.important, 200);
      expect(p.isDefault, isFalse);
      expect(NodePriorities.fromJson(_answer()).isDefault, isTrue);
    });

    test('missing or odd fields fall back to the firmware defaults', () {
      final p = NodePriorities.fromJson({'public': '70', 'direct': null});
      expect(p.publicMsg, 70);
      expect(p.direct, 128);
      expect(p.globalCap, 128);
      expect(p.rangeOf('direct'), (64, 199));
      expect(p.rangeOf('globalCap'), (64, 254));
      expect(p.rangeOf('announce'), (1, 199));
    });

    test('ranges follow the firmware: types 1-199, direct from 64, cap 64-254', () {
      const p = NodePriorities();
      expect(p.invalid({'public': '1', 'channel': '199', 'direct': '64', 'announce': '5', 'globalCap': '254'}), isEmpty);
      expect(p.invalid({'public': '0'}), ['public']);
      expect(p.invalid({'public': '200'}), ['public']);
      expect(p.invalid({'direct': '63'}), ['direct']);
      expect(p.invalid({'globalCap': '63'}), ['globalCap']);
      expect(p.invalid({'globalCap': '255'}), ['globalCap']);
      expect(p.invalid({'announce': 'abc', 'channel': ''}), ['channel', 'announce']);
      expect(p.invalid({'public': ' 80 '}), isEmpty);
    });

    test('only changed values are sent', () {
      const p = NodePriorities();
      expect(p.changes({'public': '64', 'channel': '64', 'direct': '128', 'announce': '32', 'globalCap': '128'}), isEmpty);
      expect(p.changes({'public': '90', 'direct': '128', 'globalCap': ' 100'}), {'public': 90, 'globalCap': 100});
    });
  });

  group('RouteBackTracker', () {
    test('records a routeBack event and forgets it after 30 minutes', () {
      final t = RouteBackTracker();
      final at = DateTime(2026, 12, 15, 10);
      expect(t.record({'type': 'routeBack', 'address': 'Deki@Zemun', 'hops': 3}, now: at), 'deki@zemun');
      expect(t.hopsTo('deki@zemun', now: at.add(const Duration(minutes: 29))), 3);
      expect(t.hopsTo('DEKI@zemun ', now: at), 3);
      expect(t.hopsTo('deki@zemun', now: at.add(const Duration(minutes: 31))), isNull);
      // Gone for good once expired
      expect(t.hopsTo('deki@zemun', now: at), isNull);
    });

    test('broken events are ignored, and dismiss removes the offer', () {
      final t = RouteBackTracker();
      expect(t.record({'type': 'routeBack'}), isNull);
      expect(t.record({'type': 'routeBack', 'address': 'nobody'}), isNull);
      expect(t.record({'type': 'routeBack', 'address': 'ana@beograd'}), 'ana@beograd');
      expect(t.hopsTo('ana@beograd'), 0);
      t.dismiss('Ana@Beograd');
      expect(t.hopsTo('ana@beograd'), isNull);
    });

    test('failedTo picks only failed direct messages to that node, oldest first', () {
      final messages = [
        _out('deki@zemun', MessageStatus.failed, id: 3, minute: 5),
        _out('deki@zemun', MessageStatus.delivered, id: 4, minute: 6),
        _out('deki@zemun', MessageStatus.failed, id: 1, minute: 1),
        _out('ana@beograd', MessageStatus.failed, id: 5, minute: 2),
        _out('svet', MessageStatus.failed, id: 6, public: true),
        _out('deki@zemun', MessageStatus.queued, id: 7, minute: 8),
      ];
      expect(RouteBackTracker.failedTo(messages, 'Deki@Zemun').map((m) => m.id), [1, 3]);
      expect(RouteBackTracker.failedTo(messages, 'nobody@x'), isEmpty);
    });
  });

  group('Priorities form', () {
    testWidgets('shows the values and saves only what changed', (tester) async {
      Map<String, dynamic>? saved;
      await tester.pumpWidget(_app(PrioritiesForm(
        priorities: NodePriorities.fromJson(_answer(public: 90)),
        onSave: (c) => saved = c,
        onReset: () {},
      )));
      expect(find.text('90'), findsOneWidget);
      expect(find.text('Direct messages'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('priority-direct')), '170');
      await tester.ensureVisible(find.byKey(const ValueKey('priorities-save')));
      await tester.tap(find.byKey(const ValueKey('priorities-save')));
      await tester.pump();
      expect(saved, {'direct': 170});
    });

    testWidgets('a value out of range is not sent and shows the range', (tester) async {
      Map<String, dynamic>? saved;
      await tester.pumpWidget(_app(PrioritiesForm(
        priorities: const NodePriorities(),
        onSave: (c) => saved = c,
        onReset: () {},
      )));
      await tester.enterText(find.byKey(const ValueKey('priority-direct')), '20');
      await tester.ensureVisible(find.byKey(const ValueKey('priorities-save')));
      await tester.tap(find.byKey(const ValueKey('priorities-save')));
      await tester.pump();
      expect(saved, isNull);
      expect(find.text('Between 64 and 199'), findsOneWidget);
    });

    testWidgets('reset is off while the defaults are in use', (tester) async {
      var resets = 0;
      await tester.pumpWidget(_app(PrioritiesForm(
        priorities: const NodePriorities(),
        onSave: (_) {},
        onReset: () => resets++,
      )));
      await tester.ensureVisible(find.byKey(const ValueKey('priorities-reset')));
      await tester.tap(find.byKey(const ValueKey('priorities-reset')));
      expect(resets, 0);

      await tester.pumpWidget(_app(PrioritiesForm(
        key: const ValueKey('changed'),
        priorities: NodePriorities.fromJson(_answer(cap: 100, capped: 4)),
        onSave: (_) {},
        onReset: () => resets++,
      )));
      expect(find.text('Lowered for other subdomains so far: 4'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('priorities-reset')));
      await tester.tap(find.byKey(const ValueKey('priorities-reset')));
      expect(resets, 1);
    });

    testWidgets('Serbian labels', (tester) async {
      await tester.pumpWidget(_app(
        PrioritiesForm(priorities: const NodePriorities(), onSave: (_) {}, onReset: () {}),
        locale: const Locale('sr'),
      ));
      expect(find.text('Директне поруке'), findsOneWidget);
      expect(find.textContaining('Од 200 навише'), findsOneWidget);
    });
  });

  group('Reachable again banner', () {
    testWidgets('counts failed messages and offers to resend', (tester) async {
      var resent = 0, dismissed = 0;
      await tester.pumpWidget(_app(RouteBackBanner(
        failed: 2,
        onResend: () => resent++,
        onDismiss: () => dismissed++,
      )));
      expect(find.text('This node can be reached again. 2 messages failed earlier.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('route-back-resend')));
      await tester.tap(find.text('Not now'));
      expect(resent, 1);
      expect(dismissed, 1);
    });

    testWidgets('buttons wait while resending', (tester) async {
      var resent = 0;
      await tester.pumpWidget(_app(RouteBackBanner(failed: 1, busy: true, onResend: () => resent++, onDismiss: () {})));
      expect(find.text('This node can be reached again. 1 message failed earlier.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('route-back-resend')));
      expect(resent, 0);
    });

    testWidgets('Serbian plural forms', (tester) async {
      for (final (count, text) in [
        (1, '1 порука раније није стигла.'),
        (3, '3 поруке раније нису стигле.'),
        (5, '5 порука раније није стигло.'),
      ]) {
        await tester.pumpWidget(_app(
          RouteBackBanner(key: ValueKey(count), failed: count, onResend: () {}, onDismiss: () {}),
          locale: const Locale('sr'),
        ));
        expect(find.textContaining(text), findsOneWidget, reason: 'count $count');
      }
    });
  });

  group('Stats and notifications', () {
    test('route-back counters are read', () {
      final s = NetworkStats.fromJson({'routesBackSent': 2, 'routesBackHeard': 1});
      expect(s.routesBackSent, 2);
      expect(s.routesBackHeard, 1);
      expect(NetworkStats.fromJson({}).routesBackSent, 0);
    });

    testWidgets('the stats view shows routes back only when there were some', (tester) async {
      await tester.pumpWidget(_app(NetworkStatsView(stats: NetworkStats.fromJson({'routesBackSent': 2, 'routesBackHeard': 1}))));
      expect(find.text('Routes back (told / heard)'), findsOneWidget);
      expect(find.text('2 / 1'), findsOneWidget);
      await tester.pumpWidget(_app(NetworkStatsView(stats: NetworkStats.fromJson({}))));
      expect(find.text('Routes back (told / heard)'), findsNothing);
    });

    test('notification names the node', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final sr = lookupAppLocalizations(const Locale('sr'));
      final t = NotificationText.forRouteBack('deki@zemun', en);
      expect(t.title, 'deki@zemun');
      expect(t.body, 'deki@zemun can be reached again');
      expect(t.urgent, isFalse);
      expect(NotificationText.forRouteBack('deki@zemun', sr).body, 'deki@zemun је поново доступан');
    });
  });
}
