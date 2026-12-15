import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/mesh_message.dart';
import 'package:realmesh_mobile/models/quick_messages.dart';
import 'package:realmesh_mobile/screens/quick_messages_screen.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

// The answer to "quickMessages", as firmware 0.14.0's quickCommand builds it
Map<String, dynamic> _answer({List<String> texts = QuickMessages.defaults, bool isDefault = true}) => {
  'texts': texts,
  'default': isDefault,
  'max': 8,
  'maxBytes': 60,
};

class _Form {
  final List<List<String>> saved = [];
  int resets = 0;

  Widget build(QuickMessages q, {bool busy = false, Locale locale = const Locale('en')}) => _app(
    QuickMessagesForm(quick: q, busy: busy, onSave: saved.add, onReset: () => resets++),
    locale: locale,
  );
}

bool _enabled(WidgetTester tester, String key) {
  final w = tester.widget(find.byKey(ValueKey(key)));
  if (w is ButtonStyleButton) return w.onPressed != null;
  if (w is IconButton) return w.onPressed != null;
  throw StateError('not a button: $key');
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}

void main() {
  group('QuickMessages model', () {
    test('reads the node answer', () {
      final q = QuickMessages.fromJson(_answer(texts: ['Ево ме', 'OK'], isDefault: false));
      expect(q.texts, ['Ево ме', 'OK']);
      expect(q.isDefault, isFalse);
      expect(q.max, 8);
      expect(q.maxBytes, 60);
    });

    test('falls back to the defaults on a broken answer', () {
      final q = QuickMessages.fromJson({'texts': 'x', 'max': -1, 'maxBytes': 'a'});
      expect(q.texts, QuickMessages.defaults);
      expect(q.isDefault, isTrue);
      expect(q.max, 8);
      expect(q.maxBytes, 60);
    });

    test('the defaults match the firmware and fit its limits', () {
      const q = QuickMessages();
      expect(q.texts.length, 8);
      expect(q.texts.first, 'OK');
      expect(q.texts.last, 'Hvala!');
      expect(q.cleaned(q.texts), q.texts);
    });

    test('checks one text the way the node does', () {
      const q = QuickMessages();
      expect(q.problemWith('OK'), isNull);
      expect(q.problemWith('   '), QuickTextProblem.empty);
      expect(q.problemWith(''), QuickTextProblem.empty);
      expect(q.problemWith('a' * 60), isNull);
      expect(q.problemWith('a' * 61), QuickTextProblem.tooLong);
      // Cyrillic takes two bytes a letter: 30 fit, 31 don't
      expect(q.problemWith('ш' * 30), isNull);
      expect(q.problemWith('ш' * 31), QuickTextProblem.tooLong);
      // Spaces around don't count, the node trims them
      expect(q.problemWith('  ${'a' * 60}  '), isNull);
      expect(q.problemWith('dva\nreda'), QuickTextProblem.lineBreak);
      expect(q.problemWith('tab\there'), QuickTextProblem.lineBreak);
      expect(q.problemWith('del\u007f'), QuickTextProblem.lineBreak);
    });

    test('checks the list size', () {
      const q = QuickMessages();
      expect(q.problemWithList([]), QuickListProblem.noTexts);
      expect(q.problemWithList(['a']), QuickListProblem.none);
      expect(q.problemWithList(List.filled(8, 'a')), QuickListProblem.none);
      expect(q.problemWithList(List.filled(9, 'a')), QuickListProblem.tooMany);
      expect(q.cleaned(List.filled(9, 'a')), isNull);
      expect(q.cleaned([]), isNull);
    });

    test('cleans and compares', () {
      final q = QuickMessages.fromJson(_answer(texts: ['Ево ме', 'OK'], isDefault: false));
      expect(q.cleaned(['  Ево ме ', 'OK']), ['Ево ме', 'OK']);
      expect(q.cleaned(['Ево ме', '']), isNull);
      expect(q.sameAs([' Ево ме', 'OK ']), isTrue);
      expect(q.sameAs(['OK', 'Ево ме']), isFalse);
      expect(q.sameAs(['Ево ме']), isFalse);
      expect(q.bytesLeft('Ево ме'), 60 - 11);
      expect(q.bytesLeft('${'a' * 61} '), -1);
    });
  });

  group('quickSent as a message', () {
    final at = DateTime(2026, 12, 15, 12);

    test('a text to everyone', () {
      final m = quickSentMessage(
        {'type': 'quickSent', 'id': 42, 'index': 1, 'text': 'Stizem uskoro', 'to': '', 'button': true},
        ownAddress: 'ana@test',
        at: at,
      );
      expect(m.id, 42);
      expect(m.from, 'ana@test');
      expect(m.to, 'svet');
      expect(m.text, 'Stizem uskoro');
      expect(m.isPublic, isTrue);
      expect(m.isOutgoing, isTrue);
      expect(m.status, MessageStatus.broadcast);
      expect(m.timestamp, at);
    });

    test('a reply to one node waits for its receipt', () {
      final m = quickSentMessage({'id': 7, 'text': 'OK', 'to': 'mika@test'}, ownAddress: 'ana@test');
      expect(m.to, 'mika@test');
      expect(m.isPublic, isFalse);
      expect(m.peer, 'mika@test');
      expect(m.status, MessageStatus.queued);
    });

    test('the answer to sendQuick has the same shape', () {
      final m = quickSentMessage({'id': 9, 'index': 0, 'text': 'OK', 'to': 'svet'}, ownAddress: 'a@b');
      expect(m.isPublic, isTrue);
      expect(m.id, 9);
    });

    test('missing fields do not break it', () {
      final m = quickSentMessage({}, ownAddress: '');
      expect(m.id, 0);
      expect(m.text, '');
      expect(m.isPublic, isTrue);
    });
  });

  group('Quick messages editor', () {
    testWidgets('shows every text with a byte counter', (tester) async {
      final form = _Form();
      await tester.pumpWidget(form.build(const QuickMessages()));
      for (var i = 0; i < 8; i++) {
        expect(find.byKey(ValueKey('quick-$i')), findsOneWidget);
      }
      expect(find.text('Text 1'), findsOneWidget);
      expect(find.text('58 bytes left'), findsOneWidget); // OK
      expect(find.text('At most 8 texts'), findsOneWidget);
      expect(_enabled(tester, 'quick-add'), isFalse);
      expect(_enabled(tester, 'quick-save'), isFalse);
      expect(_enabled(tester, 'quick-reset'), isFalse);
      expect(_enabled(tester, 'quick-up-0'), isFalse);
      expect(_enabled(tester, 'quick-up-1'), isTrue);
    });

    testWidgets('saves a changed list, trimmed', (tester) async {
      final form = _Form();
      await tester.pumpWidget(form.build(const QuickMessages()));
      await tester.enterText(find.byKey(const ValueKey('quick-0')), '  Ево ме  ');
      await tester.pump();
      expect(_enabled(tester, 'quick-save'), isTrue);
      await _tap(tester, find.byKey(const ValueKey('quick-save')));
      await tester.pump();
      expect(form.saved.single.first, 'Ево ме');
      expect(form.saved.single.length, 8);
    });

    testWidgets('a too long text shows at once and is not saved', (tester) async {
      final form = _Form();
      await tester.pumpWidget(form.build(const QuickMessages()));
      await tester.enterText(find.byKey(const ValueKey('quick-0')), 'ш' * 31);
      await tester.pump();
      expect(find.text('At most 60 bytes (Cyrillic letters take two)'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('quick-save')));
      await tester.pump();
      expect(form.saved, isEmpty);
    });

    testWidgets('an empty text is pointed out only after Save', (tester) async {
      final form = _Form();
      await tester.pumpWidget(form.build(const QuickMessages()));
      await tester.enterText(find.byKey(const ValueKey('quick-2')), '   ');
      await tester.pump();
      expect(find.text('Write something or remove this text'), findsNothing);
      await _tap(tester, find.byKey(const ValueKey('quick-save')));
      await tester.pump();
      expect(find.text('Write something or remove this text'), findsOneWidget);
      expect(form.saved, isEmpty);
    });

    testWidgets('removing, adding and moving texts', (tester) async {
      final form = _Form();
      final q = QuickMessages.fromJson(_answer(texts: ['jedan', 'dva'], isDefault: false));
      await tester.pumpWidget(form.build(q));
      expect(_enabled(tester, 'quick-add'), isTrue);
      expect(_enabled(tester, 'quick-reset'), isTrue);
      await _tap(tester, find.byKey(const ValueKey('quick-up-1')));
      await tester.pump();
      await _tap(tester, find.byKey(const ValueKey('quick-add')));
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('quick-2')), 'tri');
      await tester.pump();
      await _tap(tester, find.byKey(const ValueKey('quick-save')));
      await tester.pump();
      expect(form.saved.single, ['dva', 'jedan', 'tri']);
      // The last text cannot be removed
      await _tap(tester, find.byKey(const ValueKey('quick-remove-2')));
      await tester.pump();
      await _tap(tester, find.byKey(const ValueKey('quick-remove-1')));
      await tester.pump();
      expect(find.byKey(const ValueKey('quick-1')), findsNothing);
      expect(_enabled(tester, 'quick-remove-0'), isFalse);
      await _tap(tester, find.byKey(const ValueKey('quick-reset')));
      expect(form.resets, 1);
    });

    testWidgets('an unchanged list after edits is not sent again', (tester) async {
      final form = _Form();
      final q = QuickMessages.fromJson(_answer(texts: ['jedan'], isDefault: false));
      await tester.pumpWidget(form.build(q));
      await tester.enterText(find.byKey(const ValueKey('quick-0')), 'jedan ');
      await tester.pump();
      expect(_enabled(tester, 'quick-save'), isFalse);
    });

    testWidgets('nothing can be changed while saving', (tester) async {
      final form = _Form();
      final q = QuickMessages.fromJson(_answer(texts: ['a', 'b'], isDefault: false));
      await tester.pumpWidget(form.build(q, busy: true));
      expect(_enabled(tester, 'quick-add'), isFalse);
      expect(_enabled(tester, 'quick-save'), isFalse);
      expect(_enabled(tester, 'quick-reset'), isFalse);
      expect(_enabled(tester, 'quick-remove-0'), isFalse);
      final field = tester.widget<TextField>(find.byKey(const ValueKey('quick-0')));
      expect(field.enabled, isFalse);
    });

    testWidgets('in Serbian', (tester) async {
      final form = _Form();
      await tester.pumpWidget(form.build(const QuickMessages(), locale: const Locale('sr')));
      expect(find.text('Текст 1'), findsOneWidget);
      expect(find.text('Највише 8 текстова'), findsOneWidget);
      expect(find.text('Врати текстове чвора'), findsOneWidget);
    });
  });
}
