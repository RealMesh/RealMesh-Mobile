import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import '../models/mesh_message.dart';
import '../models/waypoint.dart';

/// What a notification should say, decided without any plugin so it can
/// be tested. Null: no notification.
class NotificationText {
  final String title;
  final String body;
  final bool urgent;
  const NotificationText(this.title, this.body, {this.urgent = false});

  static NotificationText? forMessage(MeshMessage message, AppLocalizations l10n) {
    if (message.isOutgoing) return null;
    if (message.isEmergency) {
      return NotificationText('${l10n.emergency} · ${message.from}', message.text, urgent: true);
    }
    // Old public messages fetched from a backbone node: no buzz for each
    if (message.isMissedEarlier) return null;
    final title = message.isPublic
        ? '${message.from} · svet'
        : message.channel != null
            ? '${message.from} · #${message.channel}'
            : message.from;
    final body = message.text.length > 200 ? '${message.text.substring(0, 200)}…' : message.text;
    return NotificationText(title, body);
  }

  static NotificationText? forKeyEvent(String peer, String event, AppLocalizations l10n) {
    if (event != 'changed') return null;
    return NotificationText(peer, l10n.keyChangedWarning, urgent: true);
  }

  /// Another node holds the connected node's name.
  static NotificationText forNameTaken(String address, AppLocalizations l10n) =>
      NotificationText('RealMesh', l10n.nameTakenNotification(address), urgent: true);

  /// A node with failed messages can be reached again.
  static NotificationText forRouteBack(String address, AppLocalizations l10n) =>
      NotificationText(address, l10n.routeBackNotice(address));

  static NotificationText forWaypoint(Waypoint w, AppLocalizations l10n) =>
      NotificationText(l10n.waypointNoticeTitle(w.author), w.note.isEmpty ? w.name : '${w.name}: ${w.note}');
}

/// Shows phone notifications for messages that arrive while the app is not
/// on screen. Public messages can be switched off separately.
class NotificationService with WidgetsBindingObserver {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _prefEnabled = 'notify_enabled';
  static const _prefPublic = 'notify_public';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _inForeground = true;
  int _nextId = 1;

  bool enabled = true;
  bool publicMessages = true;

  /// The app's current language, for the notification texts.
  Locale Function() locale = () => const Locale('sr');

  Future<void> init() async {
    WidgetsBinding.instance.addObserver(this);
    final prefs = await SharedPreferences.getInstance();
    enabled = prefs.getBool(_prefEnabled) ?? true;
    publicMessages = prefs.getBool(_prefPublic) ?? true;
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );
      await _plugin.initialize(settings);
      _ready = true;
    } catch (e) {
      debugPrint('Notifications unavailable: $e');
    }
  }

  /// Asks the user once (Android 13+, iOS). Returns false if refused.
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return await ios.requestPermissions(alert: true, sound: true, badge: true) ?? false;
    return true;
  }

  Future<void> setEnabled(bool value) async {
    enabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefEnabled, value);
    if (value) await requestPermission();
  }

  Future<void> setPublicMessages(bool value) async {
    publicMessages = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefPublic, value);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _inForeground = state == AppLifecycleState.resumed;
  }

  void onMessage(MeshMessage message) {
    if (message.isPublic && !message.isEmergency && !publicMessages) return;
    final text = NotificationText.forMessage(message, lookupAppLocalizations(locale()));
    if (text != null) _show(text);
  }

  void onKeyEvent(String peer, String event) {
    final text = NotificationText.forKeyEvent(peer, event, lookupAppLocalizations(locale()));
    if (text != null) _show(text);
  }

  void onNameTaken(String address) => _show(NotificationText.forNameTaken(address, lookupAppLocalizations(locale())));

  void onWaypoint(Waypoint w) => _show(NotificationText.forWaypoint(w, lookupAppLocalizations(locale())));

  void onRouteBack(String address) => _show(NotificationText.forRouteBack(address, lookupAppLocalizations(locale())));

  void _show(NotificationText text) {
    // On screen the app shows it already; an SOS always gets through
    if (!_ready || !enabled || (_inForeground && !text.urgent)) return;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        text.urgent ? 'realmesh_urgent' : 'realmesh_messages',
        text.urgent ? 'SOS' : 'Messages',
        importance: text.urgent ? Importance.max : Importance.high,
        priority: text.urgent ? Priority.max : Priority.high,
        category: text.urgent ? AndroidNotificationCategory.alarm : AndroidNotificationCategory.message,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        interruptionLevel: text.urgent ? InterruptionLevel.timeSensitive : InterruptionLevel.active,
      ),
    );
    _plugin.show(_nextId++, text.title, text.body, details);
  }
}
