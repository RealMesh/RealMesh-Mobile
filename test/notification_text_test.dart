import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/mesh_message.dart';
import 'package:realmesh_mobile/services/notification_service.dart';

MeshMessage _msg({bool out = false, bool public = false, bool sos = false, String text = 'zdravo'}) => MeshMessage(
      id: 1,
      from: 'deki@zemun',
      to: public ? 'svet' : 'mika@zemun',
      text: text,
      isPublic: public,
      isOutgoing: out,
      isEmergency: sos,
      timestamp: DateTime(2026),
      status: out ? MessageStatus.queued : MessageStatus.received,
    );

void main() {
  final l10n = lookupAppLocalizations(const Locale('sr'));

  test('received messages get a notification, own ones not', () {
    expect(NotificationText.forMessage(_msg(out: true), l10n), isNull);
    final direct = NotificationText.forMessage(_msg(), l10n)!;
    expect(direct.title, 'deki@zemun');
    expect(direct.urgent, isFalse);
    expect(NotificationText.forMessage(_msg(public: true), l10n)!.title, contains('svet'));
  });

  test('SOS and key changes are urgent', () {
    expect(NotificationText.forMessage(_msg(public: true, sos: true), l10n)!.urgent, isTrue);
    expect(NotificationText.forKeyEvent('deki@zemun', 'changed', l10n)!.urgent, isTrue);
    expect(NotificationText.forKeyEvent('deki@zemun', 'learned', l10n), isNull);
  });

  test('long texts are shortened', () {
    final body = NotificationText.forMessage(_msg(text: 'a' * 400), l10n)!.body;
    expect(body.length, 201);
  });
}
