# CLAUDE.md: working on the RealMesh app

Notes for Claude Code (and anyone else) picking up this repository.
The owner writes in Serbian Cyrillic; answer in Serbian Cyrillic.

## Where things stand

- App **1.0.0+5**, made for firmware **1.0.0** (protocol 4, frozen). Every
  screen is built and `flutter test` passes (265 tests), but the app has not
  been tried against a real node yet.
- From now on every release is a **patch version**: 1.0.1, 1.0.2 and so on.
  The build number after `+` always goes up (1.0.1+6, 1.0.2+7, ...).
- Work is committed straight to `main` (no pull requests; the owner asked for
  this).
- The firmware and its docs are in
  [RealMesh-Firmware](https://github.com/RealMesh/RealMesh-Firmware). Its
  API.md is the reference for every command and event; its CLAUDE.md
  explains the firmware side.

## Next: 1.0.1

The firmware's next release adds `dutyOverride` (on by default): the node
stops holding packets for the hourly airtime budget. The app needs a switch
for it in node settings (sent with `setSettings`, read from `settings`),
shown only when the node reports the field, with this warning under it: in
the EU the 869.4-869.65 MHz band allows at most 10% transmit time, so with
the override on the owner is responsible for staying within local rules.
While it is on, `duty` and `dutyCycleUsed` read 0; show "off" or hide the
airtime bar instead of 0%. Details: the firmware's CLAUDE.md and ROADMAP.md.

## Commands

```bash
flutter pub get
flutter gen-l10n                 # after editing lib/l10n/app_sr.arb or app_en.arb
flutter analyze                  # baseline: 11 info-level issues, no warnings or errors
flutter test                     # all tests
flutter test test/v16_packet_log_test.dart
flutter run                      # BLE needs a real phone, not an emulator
dart format -l 120 <new files>   # format only the files you add or rewrite
```

CI (`.github/workflows/build.yml`, Flutter 3.35.7) runs analyze, test and a
debug APK on every push that changes more than Markdown. Check it with:

```bash
gh api "repos/RealMesh/RealMesh-Mobile/actions/runs?per_page=4" \
  --jq '.workflow_runs[]|[.head_sha[:7],.name,.status,.conclusion]|@tsv'
```

## Code map

- `lib/providers/bluetooth_provider.dart`: the BLE connection, framing
  (`~i/n|...` frames via `services/frame_assembler.dart`), request ids
  (`rid`), events, and one method per firmware command.
- `lib/models/`: one file per feature, each with `fromJson` for the
  firmware's answer. Keep parsing tolerant: unknown fields are ignored,
  missing ones get defaults.
- `lib/screens/`: one file per screen. Most screens take a loader or the
  provider so tests can feed fake answers (see `PacketLogScreen`).
- `lib/l10n/`: every user-facing text in Serbian (`app_sr.arb`) and English
  (`app_en.arb`). Add both, then run `flutter gen-l10n`.
- `test/`: `vNN_*_test.dart` per firmware version; widget tests use
  `Key('...')` names on buttons and fields.

## Rules

- The firmware API is stable from 1.0.0: commands, fields and events stay.
  Ignore event types and fields the app doesn't know.
- An older node may not have a command. Check `firmware` in `status`, or
  handle `Unknown command: ...`, and hide the feature instead of failing.
- Every new feature gets tests (model parsing and a widget test of its
  screen), and both languages.
- Don't run the **Release APK** workflow and don't push a `v*` tag (which
  starts it) unless the owner asks.

## Making a release

1. `pubspec.yaml`: `version: 1.0.1+6` (patch up, build number up).
2. CHANGELOG.md: move "Unreleased" into a `## 1.0.1 (build 6), for
   firmware ...` section.
3. README.md: the version in the first line.
4. `flutter analyze` (no new issues) and `flutter test` pass; push to
   `main`; wait for Build to go green.
5. Only if the owner asks: run Release APK (Actions > Release APK > Run
   workflow, tag `v1.0.1`).
