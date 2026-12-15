# Changelog

Changes to the RealMesh app, newest first. Each version says which firmware
it was made for; the app also works with older firmware and hides what a
node doesn't support.

## Versions from 1.0.0 on

- Releases after 1.0.0 are patch versions only: 1.0.1, 1.0.2 and so on.
- In `pubspec.yaml` the build number after `+` goes up with every release
  (1.0.0+5, then 1.0.1+6, ...), because Android won't install an APK whose
  number is lower than the installed one.
- The firmware's BLE API keeps its commands, fields and events from 1.0.0
  on (firmware API.md, section 8). The app must ignore fields and events it
  doesn't know.

## Unreleased

Nothing yet.

## 1.0.0 (build 5), for firmware 1.0.0

- Packet log screen for firmware 0.16.0: live list of received, sent and
  dropped packets with signal and drop reason, filters, a warning when old
  entries were overwritten, on/off and clear
- Waypoints on the map and lines between neighbours (firmware 0.15.0)
- Quick messages: edit the list the node offers on its own button
  (firmware 0.14.0)
- Node time card; the app sets the node's clock when it connects
  (firmware 0.13.0)
- Archive of the public channel: settings, search from the chat, badge in
  the network list (firmware 0.12.0)
- Bulletin board: settings, network badge, quick commands in the chat
  (firmware 0.11.0)
- Backbone filter screen and counters (firmware 0.10.0)
- Priorities screen; "reachable again" banner that resends failed messages
  (firmware 0.9.0)
- Important direct messages and new counters (firmware 0.8.0)
- "Who hears me?", name-taken warning, static routes (firmware 0.7.0)
- Blocked nodes, network statistics, missed public messages from backbone
  nodes

## 0.5.0 features (no separate version number)

- Per-message status with Relayed, and resend of failed messages
- Radio region with its limits
- Private channels and a Channels tab; sharing channels and contacts by QR
- Remote admin of backbone nodes
- Home Assistant (MQTT) bridge settings
- Map of nodes with battery and temperature

## 0.4.0 (build 4)

- Pairing with the node's PIN
- Range test screen
- Encrypted direct messages: lock icon, security code, key change warning
- Client and backbone roles, battery saving on client nodes
- Phone notifications in the background
- Release workflow that publishes the APK for the web flasher

## Before 0.4.0

- Received messages and delivery status (BLE API v2), node mailbox
- SOS button with the phone's position
- Node settings: name, role, power, radio profile, restart
- Battery, Network tab with traceroute, firmware update over Bluetooth
- CI: analyze, test and build a debug APK
