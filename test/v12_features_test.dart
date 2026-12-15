import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/known_node.dart';
import 'package:realmesh_mobile/models/message_archive.dart';
import 'package:realmesh_mobile/screens/archive_screen.dart';
import 'package:realmesh_mobile/widgets/archive_command_bar.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

// One page of the answer to "archive", as firmware 0.12.0's archiveCommand builds it
Map<String, dynamic> _page({
  bool enabled = true,
  String scope = 'sub',
  String language = 'sr',
  int count = 0,
  int bytes = 0,
  int maxBytes = 524288,
  int answered = 0,
  int refused = 0,
  int errors = 0,
  int? total,
  int offset = 0,
  List<Map<String, dynamic>> messages = const [],
}) => {
  'enabled': enabled,
  'scope': scope,
  'language': language,
  'count': count,
  'bytes': bytes,
  'maxBytes': maxBytes,
  'recorded': count,
  'skipped': 0,
  'answered': answered,
  'refused': refused,
  'errors': errors,
  'total': total ?? count,
  'window': 512,
  'offset': offset,
  'messages': messages,
};

Map<String, dynamic> _msg(
  int id,
  String text, {
  String author = 'ana@bg',
  int age = 5,
  bool own = false,
  bool sos = false,
}) => {'id': id, 'author': author, 'text': text, 'age': age, if (own) 'own': true, if (sos) 'sos': true};

void main() {
  group('MessageArchive model', () {
    test('reads the node answer', () {
      final a = MessageArchive.fromJson(
        _page(
          scope: 'all',
          language: 'en',
          count: 120,
          bytes: 131072,
          maxBytes: 524288,
          answered: 4,
          refused: 1,
          errors: 2,
          total: 120,
          messages: [
            _msg(120, 'Water at the well', age: 3),
            _msg(119, 'Help at the bridge', author: 'mika@ns', sos: true),
            _msg(118, 'hello from here', author: 'me@bg', own: true),
          ],
        ),
      );
      expect(a.enabled, isTrue);
      expect(a.everything, isTrue);
      expect(a.language, 'en');
      expect(a.count, 120);
      expect(a.answered, 4);
      expect(a.refused, 1);
      expect(a.errors, 2);
      expect(a.used, closeTo(0.25, 1e-9));
      expect(a.messages.map((m) => m.id), [120, 119, 118]);
      expect(a.messages[0].ageMinutes, 3);
      expect(a.messages[1].sos, isTrue);
      expect(a.messages[1].own, isFalse);
      expect(a.messages[2].own, isTrue);
      expect(a.complete, isFalse);
    });

    test('defaults when fields are missing or odd', () {
      final a = MessageArchive.fromJson({'scope': 'world', 'language': 'de', 'count': '7', 'messages': 'nope'});
      expect(a.enabled, isFalse);
      expect(a.everything, isFalse);
      expect(a.language, 'sr');
      expect(a.count, 7);
      expect(a.messages, isEmpty);
      expect(a.used, 0);
      expect(a.complete, isTrue);
      final m = ArchiveMessage.fromJson({});
      expect(m.author, '?');
      expect(m.text, '');
    });

    test('used stays between 0 and 1', () {
      expect(MessageArchive.fromJson(_page(bytes: 900, maxBytes: 600)).used, 1);
      expect(MessageArchive.fromJson(_page(bytes: 10, maxBytes: 0)).used, 0);
    });

    test('more pages never list a message twice', () {
      final first = MessageArchive.fromJson(_page(count: 5, messages: [_msg(5, 'e'), _msg(4, 'd'), _msg(3, 'c')]));
      // A new message arrived between pages and pushed 3 along
      final next = MessageArchive.fromJson(
        _page(count: 6, answered: 2, offset: 3, messages: [_msg(3, 'c'), _msg(2, 'b'), _msg(1, 'a')]),
      );
      final both = first.withMore(next);
      expect(both.messages.map((m) => m.id), [5, 4, 3, 2, 1]);
      expect(both.count, 6);
      expect(both.answered, 2);
      expect(both.complete, isFalse); // 5 of 6
    });

    test('a search pages only as far back as the window', () {
      final a = MessageArchive.fromJson({
        ..._page(count: 5000, total: 900),
        'window': 3,
        'messages': [_msg(9, 'x'), _msg(8, 'y'), _msg(7, 'z')],
      });
      expect(a.complete, isTrue);
    });

    test('known node shows an archive from its announce', () {
      expect(KnownNode.fromJson({'address': 'a@b', 'archive': true}).hostsArchive, isTrue);
      expect(KnownNode.fromJson({'address': 'a@b'}).hostsArchive, isFalse);
    });
  });

  group('ArchiveCommands', () {
    test('the same words as the node', () {
      expect(ArchiveCommands.forLanguage('sr').archive, 'архива');
      expect(ArchiveCommands.forLanguage('sr').find, 'тражи ');
      expect(ArchiveCommands.forLanguage('sr').from, 'од ');
      expect(ArchiveCommands.forLanguage('en').archive, 'archive');
      expect(ArchiveCommands.forLanguage('de').find, 'find ');
      expect(ArchiveCommands.english.full(42), 'archive #42');
      expect(ArchiveCommands.serbian.full(7), 'архива #7');
    });
  });

  group('ArchiveView', () {
    MessageArchive archive({bool enabled = true, int count = 3, String language = 'sr', bool everything = false}) =>
        MessageArchive.fromJson(
          _page(
            enabled: enabled,
            language: language,
            scope: everything ? 'all' : 'sub',
            count: count,
            bytes: 2048,
            messages: [
              if (count > 0) _msg(3, 'Water at the well', age: 90),
              if (count > 1) _msg(2, 'Help at the bridge', author: 'mika@ns', sos: true, age: 3000),
              if (count > 2) _msg(1, 'hello', author: 'me@bg', own: true, age: 4),
            ],
          ),
        );

    Widget view(
      MessageArchive a, {
      bool busy = false,
      String search = '',
      bool bySender = false,
      void Function(Map<String, dynamic>)? onChange,
      void Function(String, bool)? onSearch,
      VoidCallback? onMore,
      VoidCallback? onClear,
    }) => ArchiveView(
      archive: a,
      busy: busy,
      search: search,
      bySender: bySender,
      onChange: onChange ?? (_) {},
      onSearch: onSearch ?? (_, _) {},
      onMore: onMore ?? () {},
      onClear: onClear ?? () {},
    );

    testWidgets('shows settings, usage and messages', (tester) async {
      await tester.pumpWidget(_app(view(archive())));
      expect(find.text('3 messages, 2 KB of 512 KB'), findsOneWidget);
      expect(find.text('Newest messages'), findsOneWidget);
      expect(find.text('Water at the well'), findsOneWidget);
      expect(find.text('#3 · ana@bg · 1 h ago'), findsOneWidget);
      expect(find.text('#2 · mika@ns · 2 days ago'), findsOneWidget);
      expect(find.text('#1 · me@bg · sent from here · 4 min ago'), findsOneWidget);
      expect(find.byIcon(Icons.sos), findsOneWidget);
      // The how-to uses the archive's own language
      expect(find.textContaining('"архива"'), findsOneWidget);
      expect(find.textContaining('"тражи words"'), findsOneWidget);
      expect(find.byKey(const ValueKey('archive-errors')), findsNothing);
      expect(find.byKey(const ValueKey('archive-more')), findsNothing);
    });

    testWidgets('switch, scope and language send changes', (tester) async {
      final changes = <Map<String, dynamic>>[];
      await tester.pumpWidget(_app(view(archive(enabled: false), onChange: changes.add)));
      await tester.tap(find.byKey(const ValueKey('archive-enabled')));
      await tester.tap(find.text('Everything heard'));
      await tester.tap(find.text('English'));
      await tester.pump();
      expect(changes, [
        {'enabled': true},
        {'scope': 'all'},
        {'language': 'en'},
      ]);
    });

    testWidgets('back to own subdomain', (tester) async {
      final changes = <Map<String, dynamic>>[];
      await tester.pumpWidget(_app(view(archive(everything: true), onChange: changes.add)));
      await tester.tap(find.text('Own subdomain'));
      expect(changes, [
        {'scope': 'sub'},
      ]);
    });

    testWidgets('search by words and by sender', (tester) async {
      final searches = <(String, bool)>[];
      await tester.pumpWidget(_app(view(archive(), onSearch: (t, s) => searches.add((t, s)))));
      await tester.enterText(find.byKey(const ValueKey('archive-search')), '  water ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('archive-by-sender')));
      await tester.tap(find.byKey(const ValueKey('archive-by-sender')));
      await tester.pump();
      expect(find.text('Sender (name or name@subdomain)'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('archive-search-clear')));
      await tester.tap(find.byKey(const ValueKey('archive-search-clear')));
      await tester.pump();
      expect(searches, [('water', false), ('water', true), ('', true)]);
    });

    testWidgets('ticking sender with no text does not search', (tester) async {
      final searches = <(String, bool)>[];
      await tester.pumpWidget(_app(view(archive(), onSearch: (t, s) => searches.add((t, s)))));
      await tester.ensureVisible(find.byKey(const ValueKey('archive-by-sender')));
      await tester.tap(find.byKey(const ValueKey('archive-by-sender')));
      expect(searches, isEmpty);
    });

    testWidgets('search results and nothing found', (tester) async {
      final found = MessageArchive.fromJson(_page(count: 40, total: 2, messages: [_msg(9, 'a'), _msg(4, 'b')]));
      await tester.pumpWidget(_app(view(found, search: 'water')));
      expect(find.text('Found: 2'), findsOneWidget);
      final none = MessageArchive.fromJson(_page(count: 40, total: 0));
      await tester.pumpWidget(_app(view(none, search: 'water')));
      expect(find.text('Nothing found.'), findsOneWidget);
      await tester.pumpWidget(_app(view(MessageArchive.fromJson(_page()))));
      expect(find.text('The archive is empty.'), findsOneWidget);
    });

    testWidgets('load more and clear call back', (tester) async {
      var more = 0;
      var cleared = 0;
      final partial = MessageArchive.fromJson(_page(count: 9, messages: [_msg(9, 'a'), _msg(8, 'b'), _msg(7, 'c')]));
      await tester.pumpWidget(_app(view(partial, onMore: () => more++, onClear: () => cleared++)));
      expect(find.text('Load more (3 of 9)'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('archive-more')));
      await tester.tap(find.byKey(const ValueKey('archive-more')));
      await tester.ensureVisible(find.byKey(const ValueKey('archive-clear')));
      await tester.tap(find.byKey(const ValueKey('archive-clear')));
      expect(more, 1);
      expect(cleared, 1);
    });

    testWidgets('empty archive has no clear button to press', (tester) async {
      var cleared = 0;
      await tester.pumpWidget(_app(view(archive(count: 0), onClear: () => cleared++)));
      await tester.ensureVisible(find.byKey(const ValueKey('archive-clear')));
      await tester.tap(find.byKey(const ValueKey('archive-clear')));
      expect(cleared, 0);
    });

    testWidgets('busy disables every control', (tester) async {
      final changes = <Map<String, dynamic>>[];
      var more = 0;
      var cleared = 0;
      final partial = MessageArchive.fromJson(_page(count: 9, messages: [_msg(9, 'a')]));
      await tester.pumpWidget(
        _app(view(partial, busy: true, onChange: changes.add, onMore: () => more++, onClear: () => cleared++)),
      );
      await tester.tap(find.byKey(const ValueKey('archive-enabled')));
      await tester.tap(find.text('Everything heard'));
      await tester.tap(find.text('English'));
      await tester.ensureVisible(find.byKey(const ValueKey('archive-more')));
      await tester.tap(find.byKey(const ValueKey('archive-more')));
      await tester.ensureVisible(find.byKey(const ValueKey('archive-clear')));
      await tester.tap(find.byKey(const ValueKey('archive-clear')));
      expect(changes, isEmpty);
      expect(more, 0);
      expect(cleared, 0);
    });

    testWidgets('counters and write errors are shown', (tester) async {
      final a = MessageArchive.fromJson(_page(count: 3, answered: 7, refused: 1, errors: 2));
      await tester.pumpWidget(_app(view(a)));
      expect(find.text('Answered 7 commands, held back 1 over the limit.'), findsOneWidget);
      expect(find.text('2 messages could not be written to flash.'), findsOneWidget);
    });

    testWidgets('Serbian texts', (tester) async {
      await tester.pumpWidget(_app(view(archive(language: 'en')), locale: const Locale('sr')));
      expect(find.text('3 порука, 2 KB од 512 KB'), findsOneWidget);
      expect(find.text('Чувај архиву јавног канала'), findsOneWidget);
      expect(find.textContaining('„archive“'), findsOneWidget);
      expect(find.textContaining('послато одавде'), findsOneWidget);
      expect(find.text('Најновије поруке'), findsOneWidget);
    });
  });

  group('ArchiveCommandBar', () {
    testWidgets('archive sends, find and from start the text', (tester) async {
      final sent = <String>[];
      final started = <String>[];
      await tester.pumpWidget(
        _app(ArchiveCommandBar(commands: ArchiveCommands.serbian, onSend: sent.add, onStart: started.add)),
      );
      await tester.tap(find.byKey(const ValueKey('archive-cmd-archive')));
      await tester.tap(find.byKey(const ValueKey('archive-cmd-find')));
      await tester.tap(find.byKey(const ValueKey('archive-cmd-from')));
      expect(sent, ['архива']);
      expect(started, ['тражи ', 'од ']);
    });

    testWidgets('disabled while a message is sending', (tester) async {
      final sent = <String>[];
      await tester.pumpWidget(
        _app(ArchiveCommandBar(commands: ArchiveCommands.english, enabled: false, onSend: sent.add, onStart: sent.add)),
      );
      await tester.tap(find.byKey(const ValueKey('archive-cmd-archive')));
      await tester.tap(find.byKey(const ValueKey('archive-cmd-find')));
      expect(sent, isEmpty);
      expect(find.text('archive'), findsOneWidget);
    });
  });
}
