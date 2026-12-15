import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/packet_log.dart';
import 'package:realmesh_mobile/screens/packet_log_screen.dart';

/// Answers `packetLog` the way firmware 0.16.0 does (RealMeshPacketLog.h and
/// RealMeshAPI::packetLogCommand): a ring of 48, sequence numbers that keep
/// counting through clear, `lost` and `more` only when reading with `since`.
class FakeLog {
  final List<Map<String, dynamic>> ring = [];
  int last = 0;
  bool on = true;
  int rx = 0, tx = 0, drop = 0;
  bool supported = true;
  final List<Map<String, dynamic>> calls = [];

  void add(
    String dir, {
    String type = 'DATA',
    int id = 0x1000,
    String from = 'ana@test',
    String to = 'mika@test',
    String? reason,
  }) {
    if (dir == 'R') rx++;
    if (dir == 'T') tx++;
    if (dir == 'D') drop++;
    if (!on) return;
    last++;
    ring.add({
      'seq': last,
      'ageMs': 1500,
      'dir': dir,
      'type': type,
      'typeCode': type == 'DATA' ? 1 : 4,
      'id': id + last,
      'part': 0,
      'hops': dir == 'R' ? 1 : 0,
      'maxHops': 7,
      'len': 42,
      'prio': 128,
      'from': from,
      'to': to,
      if (dir == 'R') 'rssi': -81,
      if (dir == 'R') 'snr': 6.25,
      'reason': ?reason,
    });
    if (ring.length > 48) ring.removeAt(0);
  }

  Future<PacketLogPage?> read({int? since, int limit = 10, bool? on, bool clear = false}) async {
    calls.add({'since': since, 'limit': limit, 'on': on, 'clear': clear});
    if (!supported) return null;
    if (on != null) this.on = on;
    if (clear) ring.clear();
    limit = limit.clamp(1, 20);
    final oldest = ring.isEmpty ? last + 1 : ring.first['seq'] as int;
    final List<Map<String, dynamic>> entries;
    final out = <String, dynamic>{};
    if (since != null) {
      entries = ring.where((e) => (e['seq'] as int) > since).take(limit).toList();
      out['lost'] = since >= last ? 0 : (oldest > since + 1 ? oldest - since - 1 : 0);
      out['more'] = entries.isNotEmpty && (entries.last['seq'] as int) < last;
    } else {
      entries = ring.length > limit ? ring.sublist(ring.length - limit) : List.of(ring);
    }
    out.addAll({
      'entries': entries,
      'lastSeq': last,
      'oldestSeq': oldest,
      'on': this.on,
      'capacity': 48,
      'received': rx,
      'sent': tx,
      'dropped': drop,
      'drops': {'duplicate': drop, 'own echo': 0, 'queue full': 0},
    });
    return PacketLogPage.fromJson(out);
  }
}

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

Future<void> _open(WidgetTester tester, FakeLog log, {Locale locale = const Locale('en')}) async {
  tester.view.physicalSize = const Size(900, 9000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _app(
      PacketLogScreen(
        every: const Duration(milliseconds: 200),
        load: ({int? since, int limit = 20, bool? on, bool clear = false}) =>
            log.read(since: since, limit: limit, on: on, clear: clear),
      ),
      locale: locale,
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
}

Finder _entry(int seq) => find.byKey(Key('packet-log-entry-$seq'));

void main() {
  group('PacketLogEntry', () {
    final at = DateTime(2026, 12, 15, 12);

    test('reads a received entry with its signal', () {
      final e = PacketLogEntry.fromJson({
        'seq': 7,
        'ageMs': 2500,
        'dir': 'R',
        'type': 'DATA',
        'typeCode': 1,
        'id': 0xab,
        'part': 2,
        'hops': 1,
        'maxHops': 7,
        'len': 60,
        'prio': 200,
        'from': 'ana@test',
        'to': 'mika@test',
        'rssi': -90,
        'snr': -3.5,
      }, readAt: at)!;
      expect(e.direction, PacketDirection.received);
      expect(e.rssi, -90);
      expect(e.snr, -3.5);
      expect(e.part, 2);
      expect(e.length, 60);
      expect(e.priority, 200);
      expect(e.reason, isNull);
      expect(e.idHex, '000000ab');
      expect(e.at, at.subtract(const Duration(milliseconds: 2500)));
      expect(e.isControl, isFalse);
    });

    test('a dropped entry keeps its reason, a sent one has none', () {
      final d = PacketLogEntry.fromJson({'seq': 1, 'dir': 'D', 'type': 'ACK', 'reason': 'duplicate'})!;
      expect(d.direction, PacketDirection.dropped);
      expect(d.reason, 'duplicate');
      expect(d.isControl, isTrue);
      final t = PacketLogEntry.fromJson({'seq': 2, 'dir': 'T', 'type': 'DATA', 'reason': 'x'})!;
      expect(t.reason, isNull);
      expect(t.rssi, isNull);
    });

    test('unknown direction or a missing sequence number is ignored', () {
      expect(PacketLogEntry.fromJson({'seq': 1, 'dir': 'X'}), isNull);
      expect(PacketLogEntry.fromJson({'dir': 'R'}), isNull);
      expect(PacketLogEntry.fromJson({'seq': 0, 'dir': 'R'}), isNull);
    });
  });

  group('PacketLogPage', () {
    test('sorts entries, skips bad ones and keeps only drop reasons that happened', () {
      final p = PacketLogPage.fromJson({
        'entries': [
          {'seq': 5, 'dir': 'T', 'type': 'DATA'},
          'junk',
          {'seq': 3, 'dir': 'R', 'type': 'ACK'},
          {'seq': 4, 'dir': '?'},
        ],
        'lastSeq': 5,
        'oldestSeq': 3,
        'on': false,
        'received': 9,
        'sent': 4,
        'dropped': 2,
        'drops': {'duplicate': 2, 'invalid': 0},
      })!;
      expect(p.entries.map((e) => e.seq), [3, 5]);
      expect(p.on, isFalse);
      expect(p.drops, {'duplicate': 2});
      expect(p.lost, 0);
      expect(p.more, isFalse);
      expect(p.capacity, 48);
    });

    test('an answer without lastSeq is not a packet log', () {
      expect(PacketLogPage.fromJson({'entries': []}), isNull);
    });
  });

  group('PacketLogBook', () {
    PacketLogPage page(List<int> seqs, int last, {int lost = 0, bool more = false, String dir = 'R'}) => PacketLogPage(
      entries: [
        for (final s in seqs) PacketLogEntry.fromJson({'seq': s, 'dir': dir, 'type': 'DATA'})!,
      ],
      lastSeq: last,
      lost: lost,
      more: more,
    );

    test('reads from where it stopped, without doubles', () {
      final b = PacketLogBook();
      expect(b.since, isNull);
      expect(b.add(page([3, 4, 5], 5)), 3);
      expect(b.since, 5);
      expect(b.add(page([5, 6], 6)), 1);
      expect(b.entries.map((e) => e.seq), [3, 4, 5, 6]);
      expect(b.since, 6);
    });

    test('with more to come it continues after the last entry it got', () {
      final b = PacketLogBook();
      b.add(page([1, 2], 2));
      b.add(page([3, 4], 9, more: true));
      expect(b.since, 4);
      b.add(page([5, 6, 7, 8, 9], 9));
      expect(b.since, 9);
      expect(b.entries.length, 9);
    });

    test('an empty log still moves the reading point', () {
      final b = PacketLogBook();
      b.add(page([], 12));
      expect(b.since, 12);
      expect(b.entries, isEmpty);
    });

    test('counts what was overwritten before it was read', () {
      final b = PacketLogBook();
      b.add(page([1], 1));
      b.add(page([60], 60, lost: 10));
      b.add(page([90], 90, lost: 5));
      expect(b.lost, 15);
      b.clear();
      expect(b.lost, 0);
      expect(b.entries, isEmpty);
    });

    test('starts over when the node restarted (numbers went back)', () {
      final b = PacketLogBook();
      b.add(page([10, 11, 12], 12));
      b.add(page([20], 20, lost: 3));
      b.add(page([1, 2], 2));
      expect(b.entries.map((e) => e.seq), [1, 2]);
      expect(b.lost, 0);
      expect(b.since, 2);
    });

    test('keeps at most ${PacketLogBook.keep} entries', () {
      final b = PacketLogBook();
      for (var i = 0; i < 20; i++) {
        b.add(page([for (var s = i * 20 + 1; s <= i * 20 + 20; s++) s], i * 20 + 20));
      }
      expect(b.entries.length, PacketLogBook.keep);
      expect(b.entries.first.seq, 400 - PacketLogBook.keep + 1);
      expect(b.entries.last.seq, 400);
    });

    test('filters newest first by direction and can hide control packets', () {
      final b = PacketLogBook();
      b.add(
        PacketLogPage(
          entries: [
            PacketLogEntry.fromJson({'seq': 1, 'dir': 'T', 'type': 'DATA'})!,
            PacketLogEntry.fromJson({'seq': 2, 'dir': 'R', 'type': 'ACK'})!,
            PacketLogEntry.fromJson({'seq': 3, 'dir': 'R', 'type': 'DATA'})!,
            PacketLogEntry.fromJson({'seq': 4, 'dir': 'D', 'type': 'DATA', 'reason': 'duplicate'})!,
          ],
          lastSeq: 4,
        ),
      );
      expect(b.filtered(null).map((e) => e.seq), [4, 3, 2, 1]);
      expect(b.filtered(PacketDirection.received).map((e) => e.seq), [3, 2]);
      expect(b.filtered(PacketDirection.received, hideControl: true).map((e) => e.seq), [3]);
      expect(b.filtered(PacketDirection.dropped).map((e) => e.seq), [4]);
    });
  });

  group('texts', () {
    testWidgets('drop reasons and ages read in both languages', (tester) async {
      late AppLocalizations en, sr;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (c) {
              en = AppLocalizations.of(c)!;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (c) {
              sr = AppLocalizations.of(c)!;
              return const SizedBox();
            },
          ),
          locale: const Locale('sr'),
        ),
      );
      expect(dropReasonText(en, 'queue full'), 'queue full');
      expect(dropReasonText(sr, 'own echo'), 'сопствени одјек');
      expect(dropReasonText(sr, 'send failed'), 'није послат');
      expect(dropReasonText(en, 'something new'), 'something new');
      for (final r in ['duplicate', 'own echo', 'invalid', 'blocked', 'filtered', 'queue full', 'send failed']) {
        expect(dropReasonText(sr, r), isNot(r), reason: r);
      }
      expect(packetAgeText(en, const Duration(seconds: 5)), '5 s ago');
      expect(packetAgeText(en, const Duration(seconds: -3)), '0 s ago');
      expect(packetAgeText(en, const Duration(seconds: 119)), '119 s ago');
      expect(packetAgeText(en, const Duration(minutes: 2)), '2 min ago');
      expect(packetAgeText(sr, const Duration(hours: 3)), 'пре 3 h');
    });
  });

  group('PacketLogScreen', () {
    testWidgets('shows entries newest first with their details and the counters', (tester) async {
      final log = FakeLog()
        ..add('T')
        ..add('R', type: 'ACK', from: 'mika@test', to: 'ana@test')
        ..add('D', reason: 'duplicate');
      await _open(tester, log);
      expect(find.text('Received 1 · sent 1 · dropped 1'), findsOneWidget);
      expect(find.text('duplicate: 1'), findsOneWidget);
      final y1 = tester.getTopLeft(_entry(1)).dy;
      final y3 = tester.getTopLeft(_entry(3)).dy;
      expect(y3, lessThan(y1));
      expect(find.textContaining('ACK  mika@test → ana@test'), findsOneWidget);
      expect(find.textContaining('-81 dBm · 6.3 dB'), findsOneWidget);
      expect(find.textContaining('· duplicate ·'), findsOneWidget);
      expect(log.calls.first['since'], isNull);
      await _close(tester);
    });

    testWidgets('older firmware gets a plain message', (tester) async {
      final log = FakeLog()..supported = false;
      await _open(tester, log);
      expect(find.textContaining('needs 0.16.0'), findsOneWidget);
      expect(find.byKey(const Key('packet-log-pause')), findsNothing);
      await _close(tester);
    });

    testWidgets('new packets show up while the screen is open', (tester) async {
      final log = FakeLog()..add('T');
      await _open(tester, log);
      expect(_entry(2), findsNothing);
      log.add('R');
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();
      expect(_entry(2), findsOneWidget);
      expect(log.calls.last['since'], 1);
      await _close(tester);
    });

    testWidgets('reads a burst of new packets page by page', (tester) async {
      final log = FakeLog()..add('T');
      await _open(tester, log);
      for (var i = 0; i < 45; i++) {
        log.add('R');
      }
      await tester.pump(const Duration(milliseconds: 250));
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      for (var s = 1; s <= 46; s++) {
        expect(_entry(s), findsOneWidget, reason: 'entry $s');
      }
      expect(find.byKey(const Key('packet-log-lost')), findsNothing);
      await _close(tester);
    });

    testWidgets('warns when packets were overwritten before the phone read them', (tester) async {
      final log = FakeLog()..add('T');
      await _open(tester, log);
      for (var i = 0; i < 60; i++) {
        log.add('R');
      }
      await tester.pump(const Duration(milliseconds: 250));
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      // Ring of 48: seq 2..13 were gone before the read
      expect(find.text('12 entries were overwritten before the phone read them'), findsOneWidget);
      expect(_entry(13), findsNothing);
      expect(_entry(14), findsOneWidget);
      expect(_entry(61), findsOneWidget);
      await _close(tester);
    });

    testWidgets('filters by direction and hides ACKs', (tester) async {
      final log = FakeLog()
        ..add('T')
        ..add('R', type: 'ACK')
        ..add('R')
        ..add('D', reason: 'queue full');
      await _open(tester, log);
      await tester.tap(find.byKey(const Key('packet-log-filter-dropped')));
      await tester.pump();
      expect(_entry(4), findsOneWidget);
      expect(_entry(1), findsNothing);
      await tester.tap(find.byKey(const Key('packet-log-filter-received')));
      await tester.pump();
      expect(_entry(2), findsOneWidget);
      expect(_entry(3), findsOneWidget);
      await tester.tap(find.byKey(const Key('packet-log-hide-control')));
      await tester.pump();
      expect(_entry(2), findsNothing);
      expect(_entry(3), findsOneWidget);
      await tester.tap(find.byKey(const Key('packet-log-filter-all')));
      await tester.pump();
      expect(_entry(1), findsOneWidget);
      await _close(tester);
    });

    testWidgets('switching the log off is sent to the node and shown', (tester) async {
      final log = FakeLog()..add('T');
      await _open(tester, log);
      await tester.tap(find.byKey(const Key('packet-log-switch')));
      await tester.pump();
      await tester.pump();
      expect(log.on, isFalse);
      expect(log.calls.last['on'], isFalse);
      expect(tester.widget<SwitchListTile>(find.byKey(const Key('packet-log-switch'))).value, isFalse);
      log.add('R');
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();
      expect(find.text('Received 1 · sent 1 · dropped 0'), findsOneWidget);
      expect(_entry(2), findsNothing);
      await _close(tester);
    });

    testWidgets('clearing asks first; cancel keeps the log', (tester) async {
      final log = FakeLog()
        ..add('T')
        ..add('R');
      await _open(tester, log);
      await tester.tap(find.byKey(const Key('packet-log-clear')));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      expect(log.calls.any((c) => c['clear'] == true), isFalse);
      expect(_entry(2), findsOneWidget);
      await tester.tap(find.byKey(const Key('packet-log-clear')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const Key('packet-log-clear-yes')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(log.ring, isEmpty);
      expect(_entry(1), findsNothing);
      expect(_entry(2), findsNothing);
      expect(find.text('Nothing logged yet'), findsOneWidget);
      // Counting goes on after the clear, and nothing reads as lost
      log.add('R');
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();
      expect(_entry(3), findsOneWidget);
      expect(find.byKey(const Key('packet-log-lost')), findsNothing);
      await _close(tester);
    });

    testWidgets('pause stops reading until resumed', (tester) async {
      final log = FakeLog()..add('T');
      await _open(tester, log);
      await tester.tap(find.byKey(const Key('packet-log-pause')));
      await tester.pump();
      final before = log.calls.length;
      log.add('R');
      await tester.pump(const Duration(milliseconds: 700));
      expect(log.calls.length, before);
      expect(_entry(2), findsNothing);
      await tester.tap(find.byKey(const Key('packet-log-pause')));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();
      expect(_entry(2), findsOneWidget);
      await _close(tester);
    });

    testWidgets('reads in Serbian', (tester) async {
      final log = FakeLog()..add('D', reason: 'blocked');
      await _open(tester, log, locale: const Locale('sr'));
      expect(find.text('Дневник пакета'), findsOneWidget);
      expect(find.text('Примљено 0 · послато 0 · одбачено 1'), findsOneWidget);
      expect(find.textContaining('блокиран пошиљалац'), findsOneWidget);
      await _close(tester);
    });
  });
}
