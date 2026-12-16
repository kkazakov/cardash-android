# CarDash — Agent Guide

## 1. Project Overview

CarDash is a Flutter/Dart Android home-screen launcher for a car tablet. Its sleek modern **Obsidian & Ceramic** visual system gives it a full-bleed automotive cockpit with neutral graphite (Obsidian dark) and porcelain (Ceramic light) palettes, `1 dp` machined hairlines, top-edge specular rims on raised surfaces, capsule utility chrome, tonal shortcut plates and a clean digital speed readout: a slim top bar with clock/date/temperature, Wi-Fi/battery pill and a dedicated Settings capsule; a left instrument column with a Speed Pod (including a 16-segment OBD-II throttle bar) and Media Deck; and an adaptive Launch Deck for Navigation, Music, Radio, pinned apps and All apps. Settings is a five-tile Hub with distinct category tones opening dedicated large-control screens; every subpage shares a raised capsule Back button beside its title, full-width content below, and a pill top-right Status Ribbon. Up to 16 Home buttons are supported, the screen stays awake by default, long-pressing empty Home opens a black night screen, and an optional four-digit PIN is requested only on cold start. Jellyfin is not part of CarDash and was removed entirely.

Stack: Flutter 3.47.8 / Dart 3.13.7, Android minSdk 29 (Android 10), compile/targetSdk 36, Kotlin bridges, AGP 9.1.0, Gradle 9.3.1, JDK 21. Package `com.wasp.cardash_launcher`. Landscape-only, tablet-first (1280×800, also 1280×720 and 1024×600).

You are the implementation agent: keep the app buildable, tested, documented, committed, and pushed. Always call this project **CarDash**.

## 2. Commands

Run from the repository root.

```bash
flutter pub get
flutter analyze
flutter test
flutter test test/home_screen_test.dart

export JAVA_HOME=/usr/lib/jvm/java-21-openjdk
flutter build apk --debug
flutter build apk --release

./tool/check.sh                  # analyze + format check + tests
./tool/emulator.sh 35            # boot the Android 15 tablet (headless)
./tool/emulator.sh 29            # boot the Android 10 tablet
./tool/install.sh debug          # build with JDK 21, install, set HOME role
./tool/install.sh release
```

ADB lives at `/opt/android-sdk/platform-tools/adb`; the SDK is at `/opt/android-sdk`. AVDs: `cardash_tablet_api35`, `cardash_tablet_api29` (1280×800, landscape). On this workstation the toolchain may be under `$HOME/.local/cardash-toolchain/{flutter,android-sdk,jdk-21.0.13.1+2}`; prefer it when present.

## 3. Architecture

- `lib/core/theme/` — `AppColors` (Obsidian dark / Ceramic light tokens including `surfaceLayer`, `borderStrong`, `borderBright`, `inkDim`, `dangerSoft`, `topHighlight`, plus `flatSurface` / `raisedSurface` helpers), `AccentChoice` (Mint/Sky/Amber/Rose/Violet/Teal; `green` storage key = Mint), `AppTheme` (Manrope 700 titles / 800 readings, 10 dp slider, 14 dp inputs), `LayoutScale` (standard/wide/compact tiers with a 1.12 interface text scale and 18 sp caption floor), `ThemeController`, `ThemePreference`.
- `lib/core/widgets/` — `CockpitPanel` (flat or raised mica surface), `CockpitButton`, `CockpitSwitch`, `CockpitSegmented`, `StatusRibbon`, `SubpageHeader`, `SubpageShell`, `BrandDots`, `AppChip`, `showHorizonOverlay`, plus `Pressable`, `AppIcon`, `AppIconImage`, `SurfaceCard`.
- `lib/data/models/` — `AppEntry`, `SlotType` (Navigation, Music, Radio), `SlotAssignment`, `SystemStatus`/`VolumeInfo`, `MediaPlayback`, OBD/GPS/Bluetooth/location/weather models, `UpdateInfo`.
- `lib/data/services/` — `NativeBridge` (`LauncherPlatform`), `TelemetryBridge` (`TelemetryPlatform`), `WeatherService`, `UpdateService`, `PinService`, `SecureStore` (`FlutterSecureStore`). No Jellyfin services.
- `lib/data/repositories/settings_repository.dart` — single source of truth for theme, night window, accent, battery visibility, slot visibility/assignments, pinned apps, onboarding, keep-awake, speed/temperature flags and sources, OBD address, weather flag. Jellyfin keys are gone.
- `lib/features/home/` — `HomeScreen`, `LauncherController`, `SystemController`, `ObdController`, `WeatherController`, `GpsSpeedController`, `TelemetrySettingsController`, `home_media_state.dart`, `pinned_app_actions.dart`, `style_icon_choices.dart`.
  - `widgets/`: `ClockBar`, `StatusCluster`, `SpeedPod`, `MediaDeck`, `LaunchGrid`, `LaunchTile` (with `LaunchSpec`), `MusicEqualizer`, `MarqueeText`, `HomeHint`, `NightModeOverlay`.
- `lib/features/settings/` — `SettingsHubScreen`, `GeneralSettingsScreen`, `HomeButtonsScreen`, `MediaSettingsScreen`, `CarDataScreen`, `BluetoothPickerSheet`, `SecuritySettingsScreen`, `UpdatesSettingsScreen`, `settings_widgets.dart`, `UpdateController`.
- `lib/features/apps/` — `AllAppsScreen` (3-column App Deck), `AppPickerSheet` (full-screen 3-column overlay).
- `lib/features/lock/` — `LockScreen`, `PinSetupScreen` (split landscape layouts), `PinPad` (`PinDots`, `PinKeypad`), `LockController`.
- `android/app/src/main/kotlin/com/wasp/cardash_launcher/` — `MainActivity`, `LauncherBridge`, `SystemBridge`, `SyuVolumeBridge`, `TelemetryBridge`, `ObdService` (Classic SPP ELM327), `MediaBridge`, `CardashNotificationListener`. There is no Jellyfin playback service/bridge/reporter and no Media3 dependency.
- `tool/` — check/emulator/install scripts. `docs/` — implementation plan, OBD notes, screenshots, redesign archive.

Rules:
- Persisted configuration goes through `SettingsRepository`; never add ad-hoc SharedPreferences keys in widgets.
- Controllers are `ChangeNotifier`s consumed with `provider`; no business logic in widgets.
- Android behavior lives behind `LauncherPlatform`/`TelemetryPlatform` so controllers stay testable.
- External apps are launched with an Intent; they are **not** embedded in the launcher.
- The PIN is app-local and checked only when the process starts.
- Jellyfin is not part of CarDash; do not reintroduce Jellyfin code, services, settings, permissions, dependencies or Home tiles.

Persistence pattern:

```dart
_slots[slot] = app.toAssignment();
await _settings.setSlot(slot, app.toAssignment());
notifyListeners();
```

## 4. Conventions

- Use `context.colors` / `AppTheme` tokens and `context.layout` (`LayoutScale`) — no hard-coded colors; scale base dp/sp sizes with `l.dp(...)`/`l.sp(...)`.
- Use shared cockpit widgets: `CockpitPanel` for flat panels and raised/selected cards (set `glowColor` for selection halos), `CockpitButton` for actions (primary/raised/danger), `CockpitSwitch` (104×58), `CockpitSegmented` for source/quality choices, `SubpageShell` + `SubpageHeader` + `StatusRibbon` for subpages. Full-screen pickers use `showHorizonOverlay` (includes a Material ancestor for TextFields).
- Obsidian & Ceramic style: neutral graphite/porcelain chrome, `1 dp` machined hairline borders (`1.5 dp` selected), `16–24 dp` architectural radii (`999` capsule radii on utility/status pills, search bars, and Back buttons), vertical top-lit satin gradient + specular top rim on raised touch surfaces. Reserve the accent for active/selected controls and readings; fixed launch slots and Settings Hub tiles use distinct tonal plates (Navigation sky, Music accent, Radio amber, All apps violet; Settings Hub: General accent, Media violet, Car data sky, Security rose, Updates amber). Do not reintroduce thick 2.5 dp outlines or 30 dp panel radii.
- All UI copy is sentence case (except CarDash). Keep copy short and functional.
- New home buttons: fixed slots are the three `SlotType` app slots; pinned apps use `LauncherController` pinned-app APIs and `style_icon_choices.dart`. All apps is always the last tile. Up to 16 total including All apps. `LaunchGrid` chooses 2×2 hero, 2×3 pilot, 3×3 mini, 4×3 vertical or 4×4 dense layouts; partial rows stay bottom-anchored.
- New native methods: add them to the platform interface, bridge class, and test fakes. System media keys use `SystemBridge.sendMediaKey` (play/pause/playPause/previous/next).
- Tests: fake `LauncherPlatform`/`TelemetryPlatform`/`SecureStore` (`test/test_fakes.dart`); `SharedPreferences.setMockInitialValues({})`; widget tests set `tester.binding.setSurfaceSize`; wrap in `MaterialApp(theme: AppTheme.light/dark())`; load Manrope/material icons only in throwaway golden tests. Test files live in `test/` and end with `_test.dart`.
- Run `dart format lib test` before committing. Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`). After every commit, push to `origin` (`git push origin <branch>`); never force-push.
- Update this file, `README.md`, and `docs/IMPLEMENTATION_PLAN.md` in the same commit as any behavior change.
- Keep the UI fast: no large blur layers, no continuously running decorative animation, prefer implicit animations under ~250 ms.

## 5. Boundaries

- NEVER embed a third-party app's UI, add an overlay/`SYSTEM_ALERT_WINDOW`, kiosk, root, or split-screen feature. External apps launch full-screen.
- NEVER add a terms-and-conditions screen, blocking first-run modal, or mandatory onboarding.
- NEVER change the application ID, HOME intent filter, landscape lock, or minSdk without human confirmation.
- NEVER re-lock on resume, screen-off, or route changes; no "Lock now" action. PIN is requested only on cold start.
- NEVER store, log, or display a plaintext PIN.
- Permissions: `INTERNET`, location and Bluetooth are approved only for OBD, Open-Meteo weather, the GPS speed fallback and the public release check; notification-listener access only for MediaSession title/progress; `REQUEST_INSTALL_PACKAGES` for the update installer; `QUERY_ALL_PACKAGES` for the launcher. There is no `POST_NOTIFICATIONS` and no `FOREGROUND_SERVICE` permission; do not add notification content, scanning, background location or background playback services.
- NEVER commit `android/local.properties`, keystores, build outputs, APKs, or secrets.
- REQUIRE human confirmation before changing signing configuration, package visibility permissions, or the repository remote.

## 6. Gotchas

- The machine default Java may be newer (27); Gradle/AGP is validated with **JDK 21**. Always set `JAVA_HOME` to a JDK 21 before builds.
- Only x86_64 system images run here; the pre-installed arm64 image cannot boot.
- `QUERY_ALL_PACKAGES` is required to list every app. Acceptable for sideloading; document it for Play distribution.
- The Flutter template uses AGP 9.1 built-in Kotlin support. Do not add the Kotlin Gradle plugin unless the build explicitly requires it.
- Impeller stays disabled through `io.flutter.embedding.android.EnableImpeller=false` in the **`<application>`** block. Flutter silently ignores this key under `<activity>`; putting it there enabled Impeller and crashed the SwiftShader emulator when Settings opened. Do not move it back.
- Immersive mode is reapplied on every `resumed` lifecycle event; Android may restore system bars after dialogs or role prompts.
- The HOME role must be granted for the dashboard to replace the tablet home screen. On the emulator use `cmd role add-role-holder`; **Settings → General → Home app** uses `RoleManager`.
- There is no Home-role banner. The one-time first-run tip uses `LauncherController.homeRoleHintShown`; do not show it again.
- The long-press hint uses `onboarding.firstLaunchAt` and `HomeHint`: visible only for the first ten minutes after a fresh installation. Upgraded installs are migrated to an expired window. `HomeScreen` reserves a hint slot only on non-compact layouts.
- Mica layout: top bar `88 dp` (clock `82 sp`, status pill + Settings `76 dp` high; both scale down inside FittedBox when needed); body gap `12 dp`; left column `492 dp` (464 wide, 404 compact); Speed Pod `264 dp` tall; Media Deck fills remaining height and binds `LayoutBuilder` scaling to `(maxW-40)/456` and `(maxH-32)/340`; Launch Deck tiles fill remaining area and scale via `LayoutScale`. `LayoutScale` tiers: `1.0` standard (header 84, ribbon 74), `0.92` wide (header 74, ribbon 64), `0.82` compact (header 66, ribbon 60); `LayoutScale.sp` / `scaledFont` multiply positive text by `1.12` and never shrink it below `18 sp` (hero Speed Pod digits stay fixed at `100 sp`; `MediaDeck` uses the same helper with its local scale). Test overflow at `1280×800`, `1280×720`, `1024×600`, 6 and 16 buttons, light and dark.
- Subpage layout has **no left rail**: `SubpageHeader` places a raised `Back` button directly beside the title, and `SubpageShell` gives the body the full available width. Lock/PIN setup keep their top-left `BrandDots` brand mark.
- Home top bar has a dedicated Settings button, not an embedded gear. `Key('settings-update-dot')` on it is the yellow update indicator.
- `CockpitPanel` uses `colors.flatSurface` (subtle vertical satin depth + `1 dp` hairline) when passive and `colors.raisedSurface` (top-lit anodized gradient, `1 dp` specular top rim, grounded contact+ambient shadow, optional accent glow) when `raised`. Full-screen overlays (`showHorizonOverlay`) inset 16 dp, include `Material`, and fade 140 ms; TextFields inside overlays require that Material ancestor. Settings Hub tiles and the Pinned app menu carry a low-opacity glyph watermark; keep it behind content and under ~7% opacity.

- `AppPickerSheet` loads apps in a post-frame callback; never call `loadApps` synchronously during `initState` (notifies providers during build).
- `LaunchTile` labels live inside the tile and scale down inside a single-text `FittedBox(scaleDown)` so long names never end in an ellipsis. Never wrap a `Row` containing `Expanded` in a `FittedBox` (unbounded width crash).
- `SpeedPod` is a plain digital readout: no gauge arc/ellipse and no GPS caption; the source pill identifies GPS vs OBD-II.
- `MediaDeck` header uses an `Expanded` inner Row + `Flexible` Volume label to avoid Ahem-font test overflow; long-press diagnostics GestureDetectors set `excludeFromSemantics: true` so the Mute button keeps its semantics label.
- Night overlay must be inside a Scaffold/Material in tests, otherwise WidgetsApp fallback text style paints yellow underlined text; in the app it is inside HomeScreen's Scaffold.
- Window/display: `FLAG_KEEP_SCREEN_ON` is controlled by `DisplayController` from `display.keepScreenOn` (default on) through `SystemBridge`; do not hard-code it in `MainActivity` or use a wake lock.
- Volume: while CarDash is foreground, `MainActivity` consumes hardware volume keys and adjusts `STREAM_MUSIC` unless `AudioManager.isVolumeFixed` is true; on fixed-volume units keys pass through and the on-screen fader is disabled with an explanation. `SystemBridge.setVolume` falls back to relative steps, then a `FLAG_SHOW_UI` write. Long-pressing the Media Deck volume label/slider toggles `SystemController.volumeDiagnostics` (raw index/max/min, fixed, source, vendor, streams, last write under `CarDashVolume`). FYT/Syu head units (Joying, Junsun, Teyes, Atoto, etc.) own the amplifier in the MCU: `SyuVolumeBridge` binds `com.syu.ms` (`app.ToolkitService`, action `com.syu.ms.toolkit`), fetches module 4, sends `cmd(0, [level])` (0–36) and subscribes to updates 2/3; `readVolume` reports `source = syu` while connected. Never make the vendor bind a hard dependency and never let a failed binder crash the app; keep the `AudioManager` fallback.
- A write that the car does not confirm must not snap back: `SystemController` keeps the requested level for a 1.6 s settle window, then marks it unconfirmed (`25%?`) until a read changes. Do not restore immediate read-back revert.
- Media: `MediaBridge` + `CardashNotificationListener` query the active MediaSession (read-only title/artist/position/duration/package); notification access is user-granted in **Settings → Media**, never prompts on resume, and never reads notification content. `SystemController` polls every ~900 ms and sends media keys (`play`, `pause`, `playPause`, `previous`, `next`). `SystemBridge.sendMediaKey` maps all five. `MediaDeck` play/pause falls back to opening the Music-slot app if no session starts. The Music tile equalizer runs only when another app reports active music and the active package is not CarDash (`home_media_state.dart`). There is no Jellyfin tile or playback service.
- OBD is Bluetooth Classic SPP, bonded-only and read-only, still requiring a real-car test. It remains connected while backgrounded and stops only on `detached`; do not restore `ObdController.stop()` on pause/hidden. All Bluetooth binder calls run on `TelemetryBridge`'s serialized `cardash-bluetooth` worker. The native worker warms up with `0100` after `ATSP0` and drains stale input before every command; keep it. Do not add a one-shot `0140` supported-PID query before the first poll. Rolling fuel economy was removed in 1.2.10; show only speed and throttle (and ambient temperature where available) — do not add MAF/fuel-rate polling without a verified source. Connection attempts are bounded (3 failures, 12 s watchdog); after exhaustion show Retry connection. While Bluetooth is off the picker opens Android Bluetooth settings; on resume reuse cached bonded devices unless unknown / Find / card open. Pairing happens in Android settings, never in CarDash. The picker lists likely OBD adapters first; **Show all paired devices** is the explicit escape hatch.
- Speed is shown only when `TelemetrySettingsController.speedEnabled` is on. OBD-II is preferred while connected and fresh; GPS fallback otherwise. Enabling speed with GPS source asks location permission at that moment; normal resume never prompts. GPS starts only with fine location+GPS; stationary noise below 2 km/h clamps to 0. The Home Speed Pod is shown whenever speed is enabled (displays `—` if no fresh data; GPS mode shows its caption; OBD mode shows the throttle bar).
- Temperature is shown only when `TelemetrySettingsController.temperatureEnabled` is on. OBD ambient is preferred while connected/fresh; Open-Meteo + one-shot location is fallback (stores no coordinates). Source selector appears only when an OBD adapter is configured and temperature enabled. Below `3°C` the pill/preview turns danger red as an ice warning. Home clock bar shows a `18°C` pill with full source/place in its semantics label; status ribbon shows it too when available.
- Jellyfin screens, models, services, controllers, settings, tests, Kotlin Media3 service/bridge/reporter, `FOREGROUND_SERVICE*`/`POST_NOTIFICATIONS` permissions, `JellyfinPlaybackService` manifest entry, strings/drawable and Gradle media3 dependencies were deleted. Do not restore them.
- Updates use a non-blocking public GitHub release check (`UpdateService`) against `https://api.github.com/repos/kkazakov/cardash-android/releases?per_page=100`; ignores drafts/prereleases, picks highest published semver with a trusted APK asset (`cardash-android-<version>.apk`), downloads its `browser_download_url`; `LauncherBridge` accepts only HTTPS github.com URLs under `/kkazakov/cardash-android/releases/download/`. The Updates panel/button opens Android's package installer; never install silently. Yellow dot on Settings button when `UpdateController.updateAvailable`. `REQUEST_INSTALL_PACKAGES` + one-time unknown-apps permission is required.
- ADB installs: at most two attempts per connected device; if both fail, stop silently rather than looping/switching install methods.
- Night mode is a full-screen black overlay with a `216 sp` w400 ~20% white clock, date, temperature and dismiss hint; long-press only on empty Home background, tap anywhere dismisses. No brightness/wake-lock change.
- PIN: cold-start only, four digits, salted PBKDF2-HMAC-SHA256 in Keystore-backed `flutter_secure_storage`; never store/log/display plaintext. LockScreen and PinSetupScreen are split landscape layouts; PIN setup is a standalone route with a Back pill and step chip. Lock/pin logic and cooldown (5 failures → 30 s) live in `LockController`; setting/changing does not lock the current session.
- Reinstalling can clear the HOME role; re-run `tool/install.sh` or **Settings → General → Home app**. CarDash also runs as a normal app: the launcher activity intentionally has no `excludeFromRecents`; do not add a launcher keep-alive foreground service, `persistent` flag or battery exemption. On vendor firmware advise no battery restrictions/allow autostart.
- `UpdateService`, `WeatherService` and the original Jellyfin repository design used Gogs historically; current update checks use GitHub releases. Do not reintroduce `releases/` folders or raw APK links.
- Emulator helper uses host GPU; SwiftShader segfaulted on this machine's API 35 image (fallback `CARDASH_GPU=swiftshader_indirect`). Use `/opt/android-sdk/platform-tools/adb exec-out screencap -p` for screenshots; multiple adb binaries may be on PATH.
- Test/golden note: Flutter widget tests use the Ahem font (each glyph square), so layouts must use Flexible/Expanded/ellipsis/FittedBox and be overflow-tested; `flutter test` must not leave pending timers (dispose ThemeController or set `ThemePreference.light` in test harnesses).

## 7. Releasing and deploying updates

Remote: `origin` = `git@github.com:kkazakov/cardash-android.git`, branch `main`. Public repository: `https://github.com/kkazakov/cardash-android`; releases: `https://github.com/kkazakov/cardash-android/releases`. Push with `git push origin <branch>`; never force-push.

Release checklist:

1. Keep `version:` in `pubspec.yaml` and `appVersion` in `lib/core/app_version.dart` identical. Increment versionCode in `pubspec.yaml` (`version: <version>+<code>`).
2. Run `./tool/check.sh`.
3. Build the universal APK:
   `JAVA_HOME=/usr/lib/jvm/java-21-openjdk flutter build apk --release --target-platform android-arm,android-arm64,android-x64`
4. Copy the APK to a versioned filename: `cp build/app/outputs/flutter-apk/app-release.apk build/cardash-android-<version>.apk`; record `sha256sum`. `build/` is gitignored; never commit the APK or put it in the repository.
5. Commit the source, docs and version bump, then push `main`. The release tag must point at that pushed commit.
6. Create and publish a GitHub release with the APK attached (not a draft):
   ```bash
   gh release create v<version> build/cardash-android-<version>.apk \
     --repo kkazakov/cardash-android --target main \
     --title "CarDash <version>" --notes-file /tmp/cardash-<version>.md
   ```
7. Publishing the GitHub release is the deployment for in-app updates. `UpdateService` selects the highest published semver tag `vX.Y.Z` with a trusted APK asset (`cardash-android-<version>.apk`; fallback first `.apk` asset under `/kkazakov/cardash-android/releases/download/`). `LauncherBridge` accepts only HTTPS `github.com` URLs under `/kkazakov/cardash-android/releases/download/`. Do not reintroduce a `releases/` folder or raw-APK links.
8. Verify the published release: `gh release view v<version> --repo kkazakov/cardash-android --json isDraft,tagName,url,assets`; confirm `isDraft` false and asset name matches.
9. Current release build uses the project debug signing config; reuse existing debug keystore (certificate SHA-256 `C2:8E:5B:0B:E0:F8:27:EE:12:22:B0:62:9F:EE:1C:F2:7E:14:3F:78:95:86:1E:3F:34:15:A6:E5:3A:06:BE:ED`) at `android/keystore/debug.keystore` (gitignored; never commit). Never let Gradle generate a fresh key for a release. Android still requires user confirmation and unknown-apps allowance once.
10. After release APK build, optionally check ADB server `100.101.102.21:5037` (`adb -H 100.101.102.21 -P 5037 devices`); if `emulator-5554` is `device`, install release APK with at most two attempts. Skip silently if unreachable/offline; must never fail the release. Use `-H`/`-P` (server port), not `adb connect` on 5037.

## 8. GitHub credentials and CLI

- Releases use GitHub CLI (`gh`), authenticated as `kkazakov`; credentials live in the user's `~/.config/gh/hosts.yml`; never commit, print or paste tokens/credentials into chat, commit messages, logs, release bodies or shell history.
- Token needs `repo` scope for releases/assets. Legacy Gogs token files under `android/keystore/` are obsolete; never commit them.
- Verify with `gh release list --repo kkazakov/cardash-android` and `gh release view v<version> ...`. Do not claim a release is published until `isDraft` is false and the APK asset is attached.
