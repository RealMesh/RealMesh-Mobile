# RealMesh Mobile

App **1.0.0** (build 5), made for RealMesh firmware **1.0.0**. A Flutter app
that connects to a RealMesh node over Bluetooth LE to send and read
messages and to manage the node. Serbian Cyrillic is the main language,
English the second.

| Document | What it holds |
|---|---|
| [CHANGELOG.md](CHANGELOG.md) | What changed in each version |
| [CLAUDE.md](CLAUDE.md) | How to work on this code: build, tests, rules, releases |
| [Firmware API.md](https://github.com/RealMesh/RealMesh-Firmware/blob/main/API.md) | Every BLE command and event the app uses |
| [Firmware repository](https://github.com/RealMesh/RealMesh-Firmware) | Firmware, protocol, hardware test |

**Status:** every screen for firmware 1.0.0 is built and the tests pass (265),
but the app has not been tried against a real node yet. Releases after
1.0.0 are patch versions only (1.0.1, 1.0.2, ...).

## What it does

**Messages** (three tabs)
- Svet: the public channel, with sender, time and hops; emergency messages
  in red, missed messages fetched from backbone nodes
- Direct: conversations with per-message status (queued, relayed,
  delivered, failed) and resend, "important" messages, end-to-end
  encryption with a lock icon, a security code and a key change warning
- Channels: private channels with a key, shared by QR code
- SOS button that sends the phone's last position

**Home**: scan and connect, node address, role, battery, nearby backbone,
network statistics.

**Network**: known nodes by distance, traceroute, "who hears me?", range
test, remote admin of backbone nodes, map with positions, waypoints and
neighbour lines, bulletin board and archive badges.

**Node settings**: name, role, region, power, radio profile, battery saving,
pairing PIN, encryption, node time, priorities, static routes, blocked
nodes, quick messages for the node's button, packet log, bulletin board,
archive, backbone filter, MQTT / Home Assistant, firmware update over
Bluetooth, restart.

The app keeps message history on the phone, collects what the node kept
while the phone was away (node mailbox), and shows phone notifications in
the background.

## Build and run

Needs Flutter 3.35.7 (the version CI uses; Dart SDK ^3.9.2) and Java 17 for
Android builds.

```bash
flutter pub get
flutter gen-l10n          # after any change to lib/l10n/*.arb
flutter analyze
flutter test
flutter run               # on a connected phone (BLE needs a real device)
flutter build apk --debug # build/app/outputs/flutter-apk/app-debug.apk
```

The node must run firmware 0.2.0 or newer to talk to the app at all; each
newer screen needs the firmware version noted in CHANGELOG.md.

## Code map

```
lib/
  main.dart
  providers/bluetooth_provider.dart   BLE connection and every firmware command
  providers/locale_provider.dart      language switch
  models/                             one file per firmware feature, with fromJson
  screens/                            one file per screen or sheet
  widgets/                            cards and banners shared by screens
  services/                           frame assembly, firmware images, location,
                                      notifications, share links
  l10n/app_sr.arb, app_en.arb         all texts (generated code next to them)
test/                                 unit and widget tests; vNN_*_test.dart per
                                      firmware version
```

## Permissions

- Android: Bluetooth (scan, connect, advertise), location (needed for BLE
  scanning on older Android and for the SOS position), notifications,
  internet (map tiles).
- iOS: Bluetooth, camera (QR codes), location while in use (SOS position).

## CI and releases

- **Build** (`.github/workflows/build.yml`): analyze, test and a debug APK on
  every push that changes more than Markdown.
- **Release APK** (`.github/workflows/release.yml`): builds the APK and
  attaches it to a GitHub release, which the firmware's web flasher links
  to. It runs by hand or when a `v*` tag is pushed, so only push such a tag
  when you mean to publish.
