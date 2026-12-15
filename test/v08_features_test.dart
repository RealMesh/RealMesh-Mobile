import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/mesh_message.dart';
import 'package:realmesh_mobile/models/network_stats.dart';
import 'package:realmesh_mobile/screens/messages_screen.dart';
import 'package:realmesh_mobile/widgets/network_stats_view.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

// A "message" event as firmware 0.8.0's notifyMessage builds it
Map<String, dynamic> _event({bool? important, int? priority, bool emergency = false, String channel = 'direct'}) => {
      'type': 'message',
      'id': 77,
      'from': 'deki@zemun',
      'message': 'hitno',
      'channel': channel,
      'hops': 2,
      'rssi': -101,
      'snr': -3.5,
      if (emergency) 'emergency': true,
      if (important != null) 'important': important,
      if (priority != null) 'priority': priority,
    };

void main() {
  group('Important messages from the node', () {
    test('important flag or a priority of 200+ marks a message important', () {
      expect(MeshMessage.fromNotification(_event(important: true, priority: 200), 'mika@zemun').isImportant, isTrue);
      expect(MeshMessage.fromNotification(_event(priority: 254), 'mika@zemun').isImportant, isTrue);
      expect(MeshMessage.fromNotification({..._event(), 'priority': '230'}, 'mika@zemun').isImportant, isTrue);
    });

    test('ordinary priorities and older firmware are not important', () {
      expect(MeshMessage.fromNotification(_event(priority: 128), 'mika@zemun').isImportant, isFalse);
      expect(MeshMessage.fromNotification(_event(priority: 199), 'mika@zemun').isImportant, isFalse);
      expect(MeshMessage.fromNotification(_event(priority: 64, channel: 'svet'), 'mika@zemun').isImportant, isFalse);
      // 0.7.0 sends neither field
      expect(MeshMessage.fromNotification(_event(), 'mika@zemun').isImportant, isFalse);
      expect(MeshMessage.fromNotification(_event(important: false), 'mika@zemun').isImportant, isFalse);
    });

    test('SOS stays SOS and is not shown as merely important', () {
      final m = MeshMessage.fromNotification(_event(emergency: true, priority: 255), 'mika@zemun');
      expect(m.isEmergency, isTrue);
      expect(m.isImportant, isFalse);
    });

    test('the mark survives saving and loading', () {
      final m = MeshMessage.fromNotification(_event(important: true, priority: 200), 'mika@zemun');
      final back = MeshMessage.fromJson(m.toJson());
      expect(back.isImportant, isTrue);
      expect(back.text, 'hitno');
      final plain = MeshMessage.fromNotification(_event(priority: 128), 'mika@zemun');
      expect(plain.toJson().containsKey('imp'), isFalse);
      expect(MeshMessage.fromJson(plain.toJson()).isImportant, isFalse);
      // History saved by 0.7.0 apps has no mark
      expect(MeshMessage.fromJson({'id': 1, 'from': 'a@b', 'to': 'c@d', 'text': 'x', 'ts': 0}).isImportant, isFalse);
    });
  });

  group('MessageBubble', () {
    MeshMessage msg({bool important = false, bool out = false, bool sos = false}) => MeshMessage(
          id: 1,
          from: 'deki@zemun',
          to: 'mika@zemun',
          text: 'dodji',
          isPublic: false,
          isOutgoing: out,
          isEmergency: sos,
          isImportant: important,
          timestamp: DateTime(2026, 12, 15, 10, 0),
          status: out ? MessageStatus.queued : MessageStatus.received,
        );

    testWidgets('an important message carries the label in both languages', (tester) async {
      await tester.pumpWidget(_app(MessageBubble(message: msg(important: true))));
      expect(find.text('Important'), findsOneWidget);
      expect(find.byIcon(Icons.priority_high), findsOneWidget);
      await tester.pumpWidget(_app(MessageBubble(message: msg(important: true, out: true)), locale: const Locale('sr')));
      expect(find.text('Важно'), findsOneWidget);
    });

    testWidgets('ordinary and SOS messages have no important label', (tester) async {
      await tester.pumpWidget(_app(MessageBubble(message: msg())));
      expect(find.byKey(const ValueKey('important-label')), findsNothing);
      await tester.pumpWidget(_app(MessageBubble(message: msg(important: true, sos: true))));
      expect(find.byKey(const ValueKey('important-label')), findsNothing);
    });
  });

  group('MessageInput important toggle', () {
    testWidgets('appears only where it is offered and reports taps', (tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(_app(MessageInput(controller: controller, hintText: 'x', onSend: (_) {})));
      expect(find.byKey(const ValueKey('important-toggle')), findsNothing);

      var taps = 0;
      var important = false;
      await tester.pumpWidget(_app(StatefulBuilder(
        builder: (context, setState) => MessageInput(
          controller: controller,
          hintText: 'x',
          onSend: (_) {},
          important: important,
          onToggleImportant: () => setState(() {
            taps++;
            important = !important;
          }),
        ),
      )));
      expect(find.byIcon(Icons.low_priority), findsOneWidget);
      expect(find.byTooltip('Mark as important'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('important-toggle')));
      await tester.pump();
      expect(taps, 1);
      expect(find.byIcon(Icons.priority_high), findsOneWidget);
      expect(find.byTooltip('Important: on (goes ahead of other messages)'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('important-toggle')));
      await tester.pump();
      expect(find.byIcon(Icons.low_priority), findsOneWidget);
    });
  });

  group('NetworkStats 0.8.0 counters', () {
    test('are read from the stats answer and default to zero', () {
      final s = NetworkStats.fromJson({'prioritiesCapped': 3, 'routesLostSent': 2, 'routesLostHeard': 5});
      expect(s.prioritiesCapped, 3);
      expect(s.routesLostSent, 2);
      expect(s.routesLostHeard, 5);
      final old = NetworkStats.fromJson({'messagesSent': 1});
      expect(old.prioritiesCapped, 0);
      expect(old.routesLostSent, 0);
      expect(old.routesLostHeard, 0);
    });

    testWidgets('rows show only when something happened', (tester) async {
      await tester.pumpWidget(_app(const NetworkStatsView(stats: NetworkStats())));
      expect(find.textContaining('Vanished relays'), findsNothing);
      expect(find.textContaining('priority lowered'), findsNothing);

      await tester.pumpWidget(_app(const NetworkStatsView(
        stats: NetworkStats(routesLostSent: 1, routesLostHeard: 4, prioritiesCapped: 7),
      )));
      expect(find.textContaining('Vanished relays'), findsOneWidget);
      expect(find.text('1 / 4'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);

      await tester.pumpWidget(_app(const NetworkStatsView(stats: NetworkStats(routesLostHeard: 2)),
          locale: const Locale('sr')));
      expect(find.textContaining('нестали релеји'), findsOneWidget);
      expect(find.text('0 / 2'), findsOneWidget);
    });
  });
}
