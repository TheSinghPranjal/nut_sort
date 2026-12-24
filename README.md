# Nut Sort – Color Puzzle

A colour-sorting puzzle for Android and iOS, built with Flutter. Move nuts
between bolts until every colour sits together on one bolt.

## Run

```sh
flutter pub get
flutter run
```

Needs Flutter 3.41 or newer. iOS needs version 15 or later.

## Architecture

Feature-first Clean Architecture with Riverpod.

```
lib/
  main.dart       starts the app
  app/            composition root (bootstrap), router, MaterialApp
  core/           theme, l10n, audio, ads, haptics, storage
  shared/         nut and bolt artwork, reusable widgets
  features/
    gameplay/     engine, solver, validator, move history, board, controller
    levels/       level data, generator, manager, progress, level select
    powerups/  rewards/  island/  settings/  home/
```

Each feature is split into `domain` (pure Dart), `data` (storage) and
`presentation` (Riverpod and widgets). `test/unit/architecture_test.dart`
enforces the dependency rules. Only `lib/app/bootstrap.dart` connects
repositories to their implementations.

`PuzzleEngine` is pure: state in, state out. `GameController` updates the state
first and emits events; the board only animates those events, so an interrupted
animation can never corrupt a game.

## Levels

All 2000 levels are in `assets/levels/levels.json`: 1-100 are planned one by
one, then come the Master (101-500), Legend (501-1000), Mythic (1001-1500) and
Immortal (1501-2000) packs. The list, with the result of
the solvability check, is in [docs/LEVELS.md](docs/LEVELS.md).

```sh
dart run tool/generate_levels.dart             # rebuild from tool/level_plan.dart
dart run tool/generate_levels.dart --from 101  # keep 1-100, rebuild the rest
dart run tool/verify_levels.dart               # prove all are solvable, write the report
```

Saved games store a signature of their level, so changing a level discards
unfinished boards of that level but keeps stars and coins.

## Artwork and sound

Everything is original and generated from source in this repository:

```sh
python3 tool/generate_svgs.py            # icons and island
python3 tool/generate_audio.py           # effects and music
flutter test tool/render_icon_test.dart  # app icons
```

App Store icons must not have an alpha channel; convert the iOS PNGs to RGB
after rendering, for example with `ffmpeg -i in.png -pix_fmt rgb24 out.png`.
The font is Fredoka (SIL Open Font License, included).

## Tests

```sh
flutter analyze
flutter test
flutter test integration_test -d DEVICE          # resets progress on DEVICE
flutter test test/widget/screenshots_test.dart --dart-define=screenshots=true
```

## Before the first release

1. Create the app in AdMob. The project ships with Google's **test** ids, which
   earn nothing. Replace:
   - Android app id: `admobAppId=ca-app-pub-...~...` in `android/gradle.properties`
   - iOS app id: `GADApplicationIdentifier` in `ios/Runner/Info.plist`, and
     Google's current `SKAdNetworkItems` list
   - ad units: in `ad_units.json`, as `ADMOB_BANNER_*`, `ADMOB_INTERSTITIAL_*`
     and `ADMOB_REWARDED_*` for `ANDROID` and `IOS`. Release builds must pass
     `--dart-define-from-file=ad_units.json`; without it, test ads are used
2. Configure the consent message (GDPR) in AdMob under Privacy & messaging.
3. Host a privacy policy; both stores require a public URL.
4. Raise `version` in `pubspec.yaml` for every upload.

### Android

Create an upload key once, and back it up:

```sh
keytool -genkey -v -keystore ~/nut-sort-upload.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
```

Create `android/key.properties` (ignored by git):

```
storeFile=/absolute/path/to/nut-sort-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

```sh
flutter build appbundle --release --dart-define-from-file=ad_units.json
```

Upload `build/app/outputs/bundle/release/app-release.aab` to Google Play.
Without `key.properties` the build uses the debug key, which Play rejects.

### iOS

1. Open `ios/Runner.xcworkspace` and choose your team under
   Signing & Capabilities.
2. `flutter build ipa --release --dart-define-from-file=ad_units.json`
3. Upload `build/ios/ipa/*.ipa` with Transporter or Xcode Organizer.
