import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/network_stats.dart';
import 'package:realmesh_mobile/widgets/blocked_nodes_card.dart';
import 'package:realmesh_mobile/widgets/network_stats_view.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

const _json = {
  'messagesSent': 12,
  'messagesReceived': 340,
  'messagesForwarded': 51,
  'messagesDropped': 200,
  'relaysCancelled': 19,
  'hopResends': 2,
  'messagesDelivered': 9,
  'messagesFailed': 1,
  'routingTableSize': 6,
  'avgRSSI': -96.4,
  'airtimeUsedMs': 41250,
  'dutyCycleUsed': 11,
  'noiseFloor': -118,
  'receiveErrors': 4,
  'channelBusy': 7,
};

void main() {
  group('NetworkStats', () {
    test('reads the node\'s stats answer', () {
      final s = NetworkStats.fromJson(Map<String, dynamic>.from(_json));
      expect(s.sent, 12);
      expect(s.forwarded, 51);
      expect(s.relaysSkipped, 19);
      expect(s.airtimeSeconds, 41);
      expect(s.noiseFloor, -118);
      expect(s.margin, 22);
      expect(s.noisy, isFalse);
    });

    test('older firmware without noise, and nothing received yet', () {
      final s = NetworkStats.fromJson({'messagesSent': 1, 'avgRSSI': 0});
      expect(s.noiseFloor, isNull);
      expect(s.averageRssi, isNull);
      expect(s.margin, isNull);
      expect(s.noisy, isFalse);
    });

    test('a high background counts as noisy', () {
      expect(NetworkStats.fromJson({'noiseFloor': -92}).noisy, isTrue);
    });
  });

  group('NetworkStatsView', () {
    testWidgets('shows noise, airtime and counters', (tester) async {
      await tester.pumpWidget(_app(NetworkStatsView(stats: NetworkStats.fromJson(Map<String, dynamic>.from(_json)))));
      expect(find.text('Noise floor'), findsOneWidget);
      expect(find.text('-118 dBm'), findsOneWidget);
      expect(find.text('-96 dBm'), findsOneWidget);
      expect(find.text('41 s (11%)'), findsOneWidget);
      expect(find.text('51'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber), findsNothing);
    });

    testWidgets('warns when the background is loud, and hides an unknown floor', (tester) async {
      await tester.pumpWidget(_app(NetworkStatsView(stats: NetworkStats.fromJson({'noiseFloor': -90}))));
      expect(find.byIcon(Icons.warning_amber), findsOneWidget);
      await tester.pumpWidget(_app(NetworkStatsView(stats: NetworkStats.fromJson({})), locale: const Locale('sr')));
      expect(find.text('Ниво шума'), findsNothing);
      expect(find.text('Послато пакета'), findsOneWidget);
    });
  });

  group('BlockedNodesCard', () {
    testWidgets('lists blocked nodes and unblocks one', (tester) async {
      final unblocked = <String>[];
      var added = 0;
      await tester.pumpWidget(_app(BlockedNodesCard(
        blocked: const ['dosadni@zemun', 'spam@novisad'],
        hidden: 7,
        onUnblock: unblocked.add,
        onAdd: () => added++,
      )));
      expect(find.text('dosadni@zemun'), findsOneWidget);
      expect(find.text('7 messages hidden since the node started'), findsOneWidget);
      await tester.tap(find.text('Unblock').last);
      expect(unblocked, ['spam@novisad']);
      await tester.tap(find.text('Block'));
      expect(added, 1);
    });

    testWidgets('empty list, no hidden count, in Serbian', (tester) async {
      await tester.pumpWidget(_app(BlockedNodesCard(blocked: const [], onUnblock: (_) {}), locale: const Locale('sr')));
      expect(find.text('Нико није блокиран'), findsOneWidget);
      expect(find.textContaining('сакривено'), findsNothing);
      expect(find.byIcon(Icons.add), findsNothing);
    });
  });
}
