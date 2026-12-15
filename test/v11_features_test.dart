import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/bulletin_board.dart';
import 'package:realmesh_mobile/models/known_node.dart';
import 'package:realmesh_mobile/screens/board_screen.dart';
import 'package:realmesh_mobile/widgets/board_command_bar.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

// One page of the answer to "board", as firmware 0.11.0's boardCommand builds it
Map<String, dynamic> _page({
  bool enabled = true,
  String language = 'sr',
  int maxAgeDays = 14,
  int answered = 0,
  int refused = 0,
  int count = 0,
  int offset = 0,
  List<Map<String, dynamic>> posts = const [],
}) => {
  'enabled': enabled,
  'language': language,
  'maxAgeDays': maxAgeDays,
  'answered': answered,
  'refused': refused,
  'max': 40,
  'count': count,
  'offset': offset,
  'posts': posts,
};

Map<String, dynamic> _post(int id, String text, {String? topic, String author = 'ana@bg', int age = 5}) => {
  'id': id,
  'author': author,
  'text': text,
  'age': age,
  'topic': ?topic,
};

void main() {
  group('BulletinBoard model', () {
    test('reads the node answer', () {
      final b = BulletinBoard.fromJson(
        _page(
          language: 'en',
          maxAgeDays: 7,
          answered: 12,
          refused: 2,
          count: 2,
          posts: [
            _post(5, 'Water at the well', topic: 'news'),
            _post(3, 'Selling bikes'),
          ],
        ),
      );
      expect(b.enabled, isTrue);
      expect(b.language, 'en');
      expect(b.maxAgeDays, 7);
      expect(b.answered, 12);
      expect(b.refused, 2);
      expect(b.count, 2);
      expect(b.posts.map((p) => p.id), [5, 3]);
      expect(b.posts.first.topic, 'news');
      expect(b.posts.last.topic, isNull);
      expect(b.posts.first.author, 'ana@bg');
      expect(b.complete, isTrue);
    });

    test('defaults when fields are missing or odd', () {
      final b = BulletinBoard.fromJson({'language': 'de', 'maxAgeDays': '3', 'posts': 'nope'});
      expect(b.enabled, isFalse);
      expect(b.language, 'sr');
      expect(b.maxAgeDays, 3);
      expect(b.posts, isEmpty);
      expect(b.max, 40);
      final p = BoardPost.fromJson({'id': 1, 'topic': ''});
      expect(p.topic, isNull);
      expect(p.author, '?');
    });

    test('pages add up without listing a post twice', () {
      final first = BulletinBoard.fromJson(_page(count: 5, posts: [_post(9, 'a'), _post(8, 'b'), _post(7, 'c')]));
      expect(first.complete, isFalse);
      // A new post arrived between pages, so 7 shows again on the second page
      final second = BulletinBoard.fromJson(
        _page(count: 6, offset: 3, posts: [_post(7, 'c'), _post(6, 'd'), _post(5, 'e')]),
      );
      final both = first.withMore(second);
      expect(both.posts.map((p) => p.id), [9, 8, 7, 6, 5]);
      expect(both.count, 6);
      expect(both.complete, isFalse);
    });

    test('topics are counted, most posts first', () {
      final b = BulletinBoard.fromJson(
        _page(
          count: 4,
          posts: [
            _post(4, 'x', topic: 'sale'),
            _post(3, 'y', topic: 'news'),
            _post(2, 'z', topic: 'news'),
            _post(1, 'w'),
          ],
        ),
      );
      expect(b.topics.map((e) => '${e.key}:${e.value}'), ['news:2', 'sale:1']);
    });

    test('age choices keep the node value and put "until full" last', () {
      expect(BulletinBoard.fromJson(_page(maxAgeDays: 14)).ageOptions, BulletinBoard.ageChoices);
      expect(BulletinBoard.fromJson(_page(maxAgeDays: 10)).ageOptions, [3, 7, 10, 14, 30, 0]);
      expect(BulletinBoard.fromJson(_page(maxAgeDays: 200)).ageOptions, [3, 7, 14, 30, 200, 0]);
      expect(BulletinBoard.fromJson(_page(maxAgeDays: 0)).ageOptions.last, 0);
    });
  });

  group('BoardCommands', () {
    test('match the words the firmware understands', () {
      expect(BoardCommands.forLanguage('sr').list, 'листа');
      expect(BoardCommands.forLanguage('sr').read(4), 'читај 4');
      expect(BoardCommands.forLanguage('en').newPosts, 'new');
      expect(BoardCommands.forLanguage('en').read(12), 'read 12');
      expect(BoardCommands.forLanguage('de'), same(BoardCommands.english));
      expect(BoardCommands.serbian.post.endsWith(' '), isTrue);
    });
  });

  test('KnownNode reads the board flag from announces', () {
    expect(KnownNode.fromJson({'address': 'a@b', 'bbs': true}).hostsBoard, isTrue);
    expect(KnownNode.fromJson({'address': 'a@b'}).hostsBoard, isFalse);
  });

  group('BoardView', () {
    BulletinBoard board({bool enabled = true, int count = 2, String language = 'sr', int answered = 0}) =>
        BulletinBoard.fromJson(
          _page(
            enabled: enabled,
            language: language,
            count: count,
            answered: answered,
            posts: [
              if (count > 0) _post(5, 'Water at the well', topic: 'news', age: 90),
              if (count > 1) _post(3, 'Selling bikes', age: 3000),
            ],
          ),
        );

    testWidgets('shows settings and posts', (tester) async {
      await tester.pumpWidget(_app(BoardView(board: board(), onChange: (_) {}, onDelete: (_) {}, onClear: () {})));
      expect(find.text('Posts: 2 of 40'), findsOneWidget);
      expect(find.text('Water at the well'), findsOneWidget);
      expect(find.textContaining('#5 · #news · ana@bg · 1 h ago'), findsOneWidget);
      expect(find.textContaining('2 days ago'), findsOneWidget);
      expect(find.text('#news (1)'), findsOneWidget);
      // The how-to uses the board's own language
      expect(find.textContaining('"листа"'), findsOneWidget);
      expect(find.byKey(const ValueKey('board-answered')), findsNothing);
    });

    testWidgets('switch, language and age send changes', (tester) async {
      final changes = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        _app(BoardView(board: board(enabled: false), onChange: changes.add, onDelete: (_) {}, onClear: () {})),
      );
      await tester.tap(find.byKey(const ValueKey('board-enabled')));
      await tester.tap(find.text('English'));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('board-age')));
      await tester.tap(find.byKey(const ValueKey('board-age')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Until the board is full').last);
      await tester.pumpAndSettle();
      expect(changes, [
        {'enabled': true},
        {'language': 'en'},
        {'maxAgeDays': 0},
      ]);
    });

    testWidgets('delete and clear call back', (tester) async {
      final deleted = <int>[];
      var cleared = 0;
      await tester.pumpWidget(
        _app(BoardView(board: board(), onChange: (_) {}, onDelete: deleted.add, onClear: () => cleared++)),
      );
      await tester.ensureVisible(find.byKey(const ValueKey('board-delete-3')));
      await tester.tap(find.byKey(const ValueKey('board-delete-3')));
      await tester.ensureVisible(find.byKey(const ValueKey('board-clear')));
      await tester.tap(find.byKey(const ValueKey('board-clear')));
      expect(deleted, [3]);
      expect(cleared, 1);
    });

    testWidgets('empty board has no clear button to press', (tester) async {
      var cleared = 0;
      await tester.pumpWidget(
        _app(BoardView(board: board(count: 0), onChange: (_) {}, onDelete: (_) {}, onClear: () => cleared++)),
      );
      expect(find.text('No posts yet.'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('board-clear')));
      await tester.tap(find.byKey(const ValueKey('board-clear')));
      expect(cleared, 0);
    });

    testWidgets('busy disables every control', (tester) async {
      final changes = <Map<String, dynamic>>[];
      final deleted = <int>[];
      await tester.pumpWidget(
        _app(BoardView(board: board(), busy: true, onChange: changes.add, onDelete: deleted.add, onClear: () {})),
      );
      await tester.tap(find.byKey(const ValueKey('board-enabled')));
      await tester.tap(find.text('English'));
      await tester.ensureVisible(find.byKey(const ValueKey('board-delete-5')));
      await tester.tap(find.byKey(const ValueKey('board-delete-5')));
      expect(changes, isEmpty);
      expect(deleted, isEmpty);
    });

    testWidgets('counters and partial pages are shown', (tester) async {
      final b = BulletinBoard.fromJson(_page(count: 9, answered: 7, refused: 1, posts: [_post(9, 'a'), _post(8, 'b')]));
      await tester.pumpWidget(_app(BoardView(board: b, onChange: (_) {}, onDelete: (_) {}, onClear: () {})));
      expect(find.text('Answered 7 commands, held back 1 over the limit.'), findsOneWidget);
      expect(find.text('Showing 2 of 9 posts.'), findsOneWidget);
    });

    testWidgets('Serbian texts', (tester) async {
      await tester.pumpWidget(
        _app(
          BoardView(
            board: board(language: 'en'),
            onChange: (_) {},
            onDelete: (_) {},
            onClear: () {},
          ),
          locale: const Locale('sr'),
        ),
      );
      expect(find.text('Објаве: 2 од 40'), findsOneWidget);
      expect(find.textContaining('пре 1 ч'), findsOneWidget);
      expect(find.textContaining('„list“'), findsOneWidget);
      expect(find.text('Огласна табла на овом чвору'), findsOneWidget);
    });
  });

  group('BoardCommandBar', () {
    testWidgets('chips send commands and post starts the text', (tester) async {
      final sent = <String>[];
      final started = <String>[];
      await tester.pumpWidget(
        _app(BoardCommandBar(commands: BoardCommands.serbian, onSend: sent.add, onStartPost: started.add)),
      );
      await tester.tap(find.byKey(const ValueKey('board-cmd-new')));
      await tester.tap(find.byKey(const ValueKey('board-cmd-list')));
      await tester.ensureVisible(find.byKey(const ValueKey('board-cmd-help')));
      await tester.tap(find.byKey(const ValueKey('board-cmd-topics')));
      await tester.tap(find.byKey(const ValueKey('board-cmd-help')));
      await tester.tap(find.byKey(const ValueKey('board-cmd-post')));
      expect(sent, ['ново', 'листа', 'теме', 'помоћ']);
      expect(started, ['објави ']);
    });

    testWidgets('disabled while a message is sending', (tester) async {
      final sent = <String>[];
      await tester.pumpWidget(
        _app(BoardCommandBar(commands: BoardCommands.english, enabled: false, onSend: sent.add, onStartPost: sent.add)),
      );
      await tester.tap(find.byKey(const ValueKey('board-cmd-list')));
      await tester.tap(find.byKey(const ValueKey('board-cmd-post')));
      expect(sent, isEmpty);
      expect(find.text('list'), findsOneWidget);
    });
  });
}
