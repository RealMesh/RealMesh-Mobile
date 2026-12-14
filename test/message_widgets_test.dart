import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/mesh_message.dart';
import 'package:realmesh_mobile/screens/messages_screen.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

MeshMessage _msg({
  bool out = false,
  bool public = false,
  bool sos = false,
  bool enc = false,
  String text = 'zdravo',
  MessageStatus? status,
  int? hops,
  int? late,
}) =>
    MeshMessage(
      id: 1,
      from: 'deki@zemun',
      to: public ? 'svet' : 'mika@zemun',
      text: text,
      isPublic: public,
      isOutgoing: out,
      isEmergency: sos,
      isEncrypted: enc,
      timestamp: DateTime(2026, 12, 14, 9, 5),
      status: status ?? (out ? MessageStatus.queued : MessageStatus.received),
      hops: hops,
      lateMinutes: late,
    );

void main() {
  group('MessageBubble', () {
    testWidgets('a public message shows who sent it and how far away', (tester) async {
      await tester.pumpWidget(_app(MessageBubble(message: _msg(public: true, hops: 3), showSender: true)));
      expect(find.text('deki@zemun'), findsOneWidget);
      expect(find.text('zdravo'), findsOneWidget);
      expect(find.textContaining('3 hops'), findsOneWidget);
    });

    testWidgets('one hop reads as in range, and the sender can be hidden', (tester) async {
      await tester.pumpWidget(_app(MessageBubble(message: _msg(hops: 1))));
      expect(find.text('deki@zemun'), findsNothing);
      expect(find.textContaining('In range'), findsOneWidget);
    });

    testWidgets('a missed message says how late it is', (tester) async {
      await tester.pumpWidget(_app(MessageBubble(message: _msg(public: true, late: 35), showSender: true)));
      expect(find.textContaining('missed, 35 min ago'), findsOneWidget);
      await tester.pumpWidget(_app(MessageBubble(message: _msg(public: true, late: 35)), locale: const Locale('sr')));
      expect(find.textContaining('пропуштено, пре 35 мин'), findsOneWidget);
    });

    testWidgets('own messages show their status', (tester) async {
      for (final entry in {
        MessageStatus.queued: Icons.schedule,
        MessageStatus.relayed: Icons.call_made,
        MessageStatus.delivered: Icons.done_all,
        MessageStatus.failed: Icons.error_outline,
      }.entries) {
        await tester.pumpWidget(_app(MessageBubble(message: _msg(out: true, status: entry.key))));
        expect(find.byIcon(entry.value), findsOneWidget, reason: entry.key.name);
      }
    });

    testWidgets('only a failed direct message offers to send again', (tester) async {
      await tester.pumpWidget(_app(MessageBubble(message: _msg(out: true, status: MessageStatus.failed))));
      expect(find.text('Send again'), findsOneWidget);
      await tester.pumpWidget(_app(MessageBubble(message: _msg(out: true, status: MessageStatus.delivered))));
      expect(find.byIcon(Icons.refresh), findsNothing);
      await tester.pumpWidget(_app(MessageBubble(message: _msg(out: true, public: true, status: MessageStatus.failed))));
      expect(find.byIcon(Icons.refresh), findsNothing);
    });

    testWidgets('an encrypted message shows a lock', (tester) async {
      await tester.pumpWidget(_app(MessageBubble(message: _msg(enc: true))));
      expect(find.byIcon(Icons.lock), findsOneWidget);
      await tester.pumpWidget(_app(MessageBubble(message: _msg())));
      expect(find.byIcon(Icons.lock), findsNothing);
    });

    testWidgets('SOS is marked, with a map button only when it has a position', (tester) async {
      await tester.pumpWidget(_app(MessageBubble(
          message: _msg(sos: true, text: 'SOS! Pozicija 44.81234,20.45678 (pre 3 min)'))));
      expect(find.text('EMERGENCY'), findsOneWidget);
      expect(find.byIcon(Icons.map), findsOneWidget);
      await tester.pumpWidget(_app(MessageBubble(message: _msg(sos: true, text: 'SOS! Pozicija nepoznata'))));
      expect(find.byIcon(Icons.map), findsNothing);
    });
  });

  group('MessageInput', () {
    testWidgets('send passes the text on', (tester) async {
      final controller = TextEditingController();
      final sent = <String>[];
      await tester.pumpWidget(_app(MessageInput(controller: controller, hintText: 'svima', onSend: sent.add)));
      expect(find.text('svima'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'ćao svima');
      await tester.tap(find.byIcon(Icons.send));
      expect(sent, ['ćao svima']);
    });

    testWidgets('the limit counts bytes, so Cyrillic fits half as many letters', (tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(_app(MessageInput(controller: controller, hintText: '', maxLength: 10, onSend: (_) {})));
      await tester.enterText(find.byType(TextField), 'абвгдђежзи');   // 10 letters, 20 bytes
      expect(utf8.encode(controller.text).length, lessThanOrEqualTo(10));
      await tester.enterText(find.byType(TextField), 'abcdefghij');
      expect(controller.text, 'abcdefghij');
    });

    testWidgets('while sending there is a spinner and no send button', (tester) async {
      await tester.pumpWidget(_app(MessageInput(
          controller: TextEditingController(), hintText: '', sending: true, onSend: (_) {})));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byIcon(Icons.send), findsNothing);
    });
  });
}
