import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realmesh_mobile/l10n/app_localizations.dart';
import 'package:realmesh_mobile/models/mesh_message.dart';
import 'package:realmesh_mobile/services/notification_service.dart';

void main() {
  final arrived = DateTime(2026, 12, 14, 18, 0);

  test('a replayed public message is dated back and has no hop count', () {
    final m = MeshMessage.fromNotification({
      'type': 'message',
      'id': 77,
      'from': 'ana@beograd',
      'message': 'dok te nije bilo',
      'channel': 'svet',
      'hops': 0,
      'history': true,
      'ageMin': 35,
    }, 'ceca@beograd', receivedAt: arrived);
    expect(m.isMissedEarlier, isTrue);
    expect(m.lateMinutes, 35);
    expect(m.timestamp, arrived.subtract(const Duration(minutes: 35)));
    expect(m.hops, isNull);
    expect(m.isPublic, isTrue);
  });

  test('a live message is not marked late', () {
    final m = MeshMessage.fromNotification(
        {'id': 1, 'from': 'ana@beograd', 'message': 'uzivo', 'channel': 'svet', 'hops': 2},
        'ceca@beograd', receivedAt: arrived);
    expect(m.isMissedEarlier, isFalse);
    expect(m.timestamp, arrived);
    expect(m.hops, 2);
  });

  test('the late mark survives saving and loading', () {
    final m = MeshMessage.fromNotification(
        {'id': 5, 'from': 'ana@beograd', 'message': 'x', 'channel': 'svet', 'history': true, 'ageMin': 12},
        'ceca@beograd', receivedAt: arrived);
    final back = MeshMessage.fromJson(m.toJson());
    expect(back.lateMinutes, 12);
    expect(back.timestamp, m.timestamp);
    final live = MeshMessage.fromJson(MeshMessage.fromNotification(
        {'id': 6, 'from': 'ana@beograd', 'message': 'y', 'channel': 'svet'}, 'ceca@beograd').toJson());
    expect(live.lateMinutes, isNull);
  });

  test('no notification for each missed message, but SOS still alerts', () {
    final l10n = lookupAppLocalizations(const Locale('sr'));
    final old = MeshMessage.fromNotification(
        {'id': 8, 'from': 'ana@beograd', 'message': 'staro', 'channel': 'svet', 'history': true, 'ageMin': 50},
        'ceca@beograd', receivedAt: arrived);
    expect(NotificationText.forMessage(old, l10n), isNull);
    final sos = MeshMessage.fromNotification(
        {'id': 9, 'from': 'ana@beograd', 'message': 'SOS', 'channel': 'svet', 'emergency': true,
         'history': true, 'ageMin': 50},
        'ceca@beograd', receivedAt: arrived);
    expect(NotificationText.forMessage(sos, l10n)!.urgent, isTrue);
  });
}
