import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/backbone_filter.dart';
import 'package:realmesh_mobile/models/network_stats.dart';
import 'package:realmesh_mobile/screens/backbone_filter_screen.dart';
import 'package:realmesh_mobile/widgets/network_stats_view.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

// The answer to "filter" as firmware 0.10.0's filterCommand builds it
Map<String, dynamic> _answer({
  bool public = false,
  bool channels = false,
  bool traces = false,
  bool announces = false,
  List<String> blocked = const [],
  int max = 16,
  bool active = true,
  int keptSenders = 0,
  int keptTypes = 0,
}) => {
  'public': public,
  'channels': channels,
  'traces': traces,
  'announces': announces,
  'blocked': blocked,
  'max': max,
  'active': active,
  'keptSenders': keptSenders,
  'keptTypes': keptTypes,
};

void main() {
  group('BackboneFilter model', () {
    test('reads the firmware answer', () {
      final f = BackboneFilter.fromJson(
        _answer(public: true, traces: true, blocked: ['ana@beograd', '@spam'], keptSenders: 3, keptTypes: 5),
      );
      expect(f.dropPublic, isTrue);
      expect(f.dropChannels, isFalse);
      expect(f.dropTraces, isTrue);
      expect(f.dropAnnounces, isFalse);
      expect(f.blocked, ['ana@beograd', '@spam']);
      expect(f.active, isTrue);
      expect(f.kept, 8);
      expect(f.isDefault, isFalse);
      expect(f.drops('public'), isTrue);
      expect(f.drops('channels'), isFalse);
      expect(f.drops('unknown'), isFalse);
    });

    test('an empty or odd answer is no filter', () {
      final f = BackboneFilter.fromJson({'blocked': 'not a list', 'max': 'x', 'public': 'yes'});
      expect(f.isDefault, isTrue);
      expect(f.max, BackboneFilter.defaultMax);
      expect(f.active, isFalse);
      expect(BackboneFilter.fromJson({'max': '8'}).max, 8);
    });

    test('patterns follow the firmware rules', () {
      expect(BackboneFilter.validPattern('ana@beograd'), isTrue);
      expect(BackboneFilter.validPattern('@zemun'), isTrue);
      expect(BackboneFilter.validPattern('  Ana@Beograd '), isTrue);
      expect(BackboneFilter.validPattern('my-node_2@sub-1'), isTrue);
      expect(BackboneFilter.validPattern('ana'), isFalse);
      expect(BackboneFilter.validPattern('ana@'), isFalse);
      expect(BackboneFilter.validPattern('a@b@c'), isFalse);
      expect(BackboneFilter.validPattern('ана@београд'), isFalse);
      expect(BackboneFilter.validPattern('a b@c'), isFalse);
      expect(BackboneFilter.validPattern(''), isFalse);
      expect(BackboneFilter.validPattern('@${'x' * 39}'), isTrue);
      expect(BackboneFilter.validPattern('@${'x' * 40}'), isFalse);
      expect(BackboneFilter.clean('  Ana@Beograd '), 'ana@beograd');
      expect(BackboneFilter.isSubdomain('@zemun'), isTrue);
      expect(BackboneFilter.isSubdomain('ana@zemun'), isFalse);
    });

    test('says why a pattern cannot be added', () {
      final f = BackboneFilter.fromJson(_answer(blocked: ['ana@beograd']));
      expect(f.problemWith('mika@zemun'), isNull);
      expect(f.problemWith('ANA@beograd'), BlockProblem.duplicate);
      expect(f.problemWith('nope'), BlockProblem.invalid);
      final full = BackboneFilter.fromJson(_answer(blocked: ['@a', '@b'], max: 2));
      expect(full.full, isTrue);
      expect(full.problemWith('@c'), BlockProblem.full);
      // A bad pattern is reported as bad even when the list is full
      expect(full.problemWith('c'), BlockProblem.invalid);
    });
  });

  group('BackboneFilterView', () {
    testWidgets('switches send one change each', (tester) async {
      final changes = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        _app(
          BackboneFilterView(
            filter: BackboneFilter.fromJson(_answer(channels: true)),
            onChange: changes.add,
            onClear: () {},
          ),
        ),
      );
      final channels = tester.widget<SwitchListTile>(find.byKey(const ValueKey('filter-channels')));
      expect(channels.value, isTrue);
      await tester.tap(find.byKey(const ValueKey('filter-public')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('filter-channels')));
      await tester.pump();
      expect(changes, [
        {'public': true},
        {'channels': false},
      ]);
    });

    testWidgets('blocks a cleaned pattern and clears the field', (tester) async {
      final changes = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        _app(BackboneFilterView(filter: BackboneFilter.fromJson(_answer()), onChange: changes.add, onClear: () {})),
      );
      expect(find.text('Nobody is blocked'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('filter-pattern')), '  @Spam ');
      await tester.tap(find.byKey(const ValueKey('filter-block')));
      await tester.pump();
      expect(changes, [
        {'block': '@spam'},
      ]);
      expect(find.text('@Spam'), findsNothing);
    });

    testWidgets('shows why a pattern was refused and sends nothing', (tester) async {
      final changes = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        _app(
          BackboneFilterView(
            filter: BackboneFilter.fromJson(_answer(blocked: ['ana@beograd'])),
            onChange: changes.add,
            onClear: () {},
          ),
        ),
      );
      await tester.enterText(find.byKey(const ValueKey('filter-pattern')), 'ana');
      await tester.tap(find.byKey(const ValueKey('filter-block')));
      await tester.pump();
      expect(find.textContaining('name@subdomain'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('filter-pattern')), 'ana@beograd');
      await tester.tap(find.byKey(const ValueKey('filter-block')));
      await tester.pump();
      expect(find.text('Already on the list'), findsOneWidget);
      expect(changes, isEmpty);
    });

    testWidgets('unblocks from the list', (tester) async {
      final changes = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        _app(
          BackboneFilterView(
            filter: BackboneFilter.fromJson(_answer(blocked: ['ana@beograd', '@spam'])),
            onChange: changes.add,
            onClear: () {},
          ),
        ),
      );
      expect(find.byIcon(Icons.lan_outlined), findsOneWidget);
      expect(find.byIcon(Icons.person_off_outlined), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('filter-unblock-@spam')));
      await tester.pump();
      expect(changes, [
        {'unblock': '@spam'},
      ]);
    });

    testWidgets('a full list turns off adding', (tester) async {
      await tester.pumpWidget(
        _app(
          BackboneFilterView(
            filter: BackboneFilter.fromJson(_answer(blocked: ['@a', '@b'], max: 2)),
            onChange: (_) {},
            onClear: () {},
          ),
        ),
      );
      final button = tester.widget<FilledButton>(find.byKey(const ValueKey('filter-block')));
      expect(button.onPressed, isNull);
      expect(find.text('The list is full (2 at most)'), findsOneWidget);
    });

    testWidgets('a client node gets a note, a backbone node does not', (tester) async {
      await tester.pumpWidget(
        _app(
          BackboneFilterView(filter: BackboneFilter.fromJson(_answer(active: false)), onChange: (_) {}, onClear: () {}),
        ),
      );
      expect(find.byKey(const ValueKey('filter-inactive')), findsOneWidget);
      await tester.pumpWidget(
        _app(
          BackboneFilterView(filter: BackboneFilter.fromJson(_answer(active: true)), onChange: (_) {}, onClear: () {}),
        ),
      );
      expect(find.byKey(const ValueKey('filter-inactive')), findsNothing);
    });

    testWidgets('clear is off with nothing to clear, on otherwise', (tester) async {
      var cleared = 0;
      await tester.pumpWidget(
        _app(
          BackboneFilterView(filter: BackboneFilter.fromJson(_answer()), onChange: (_) {}, onClear: () => cleared++),
        ),
      );
      expect(tester.widget<OutlinedButton>(find.byKey(const ValueKey('filter-clear'))).onPressed, isNull);
      await tester.pumpWidget(
        _app(
          BackboneFilterView(
            filter: BackboneFilter.fromJson(_answer(announces: true)),
            onChange: (_) {},
            onClear: () => cleared++,
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('filter-clear')));
      expect(cleared, 1);
    });

    testWidgets('busy turns off every control', (tester) async {
      await tester.pumpWidget(
        _app(
          BackboneFilterView(
            filter: BackboneFilter.fromJson(_answer(public: true, blocked: ['@x'])),
            busy: true,
            onChange: (_) {},
            onClear: () {},
          ),
        ),
      );
      for (final type in BackboneFilter.types) {
        expect(tester.widget<SwitchListTile>(find.byKey(ValueKey('filter-$type'))).onChanged, isNull);
      }
      expect(tester.widget<FilledButton>(find.byKey(const ValueKey('filter-block'))).onPressed, isNull);
      expect(tester.widget<OutlinedButton>(find.byKey(const ValueKey('filter-clear'))).onPressed, isNull);
      expect(tester.widget<TextButton>(find.byKey(const ValueKey('filter-unblock-@x'))).onPressed, isNull);
    });

    testWidgets('kept counts show only when something was kept', (tester) async {
      await tester.pumpWidget(
        _app(BackboneFilterView(filter: BackboneFilter.fromJson(_answer()), onChange: (_) {}, onClear: () {})),
      );
      expect(find.byKey(const ValueKey('filter-kept')), findsNothing);
      await tester.pumpWidget(
        _app(
          BackboneFilterView(
            filter: BackboneFilter.fromJson(_answer(keptSenders: 2, keptTypes: 7)),
            onChange: (_) {},
            onClear: () {},
          ),
        ),
      );
      expect(find.text('Kept back so far: 2 from blocked senders, 7 by type'), findsOneWidget);
    });

    testWidgets('reads in Serbian', (tester) async {
      await tester.pumpWidget(
        _app(
          BackboneFilterView(filter: BackboneFilter.fromJson(_answer(active: false)), onChange: (_) {}, onClear: () {}),
          locale: const Locale('sr'),
        ),
      );
      expect(find.text('Блокирани пошиљаоци'), findsOneWidget);
      expect(find.textContaining('клијент'), findsOneWidget);
    });
  });

  group('stats', () {
    test('reads the filter counters', () {
      final s = NetworkStats.fromJson({'filteredSenders': 4, 'filteredTypes': 9});
      expect(s.filteredSenders, 4);
      expect(s.filteredTypes, 9);
      expect(NetworkStats.fromJson(const {}).filteredSenders, 0);
    });

    testWidgets('shows the filter row only when something was kept', (tester) async {
      await tester.pumpWidget(_app(const NetworkStatsView(stats: NetworkStats())));
      expect(find.textContaining('Filtered'), findsNothing);
      await tester.pumpWidget(
        _app(NetworkStatsView(stats: NetworkStats.fromJson({'filteredSenders': 1, 'filteredTypes': 3}))),
      );
      expect(find.text('Filtered (blocked senders / types)'), findsOneWidget);
      expect(find.text('1 / 3'), findsOneWidget);
    });
  });
}
