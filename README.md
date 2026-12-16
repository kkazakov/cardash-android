# CarDash

CarDash is a landscape Android car-dashboard launcher built with Flutter. Its sleek modern **Obsidian & Ceramic** cockpit pairs neutral graphite (dark) and architectural porcelain (light) surfaces with `1 dp` machined hairlines, top-edge specular rims, capsule utility chrome and tonal shortcut plates: a slim clock bar, a standalone **Settings** pill, an instrument column with a digital speed readout, segmented throttle meter and media deck, and an adaptive launch deck of app shortcuts. Settings is a five-tile hub with distinct category tones opening dedicated large-control panels, and every subpage places a capsule **Back** button beside its title, full-width content below, and a pill status ribbon top-right.

CarDash does not include Jellyfin or any embedded music-library client. Music control follows the active Android media session.

<p align="center">
  <em>Built for 10-inch landscape tablets at 1280×800 and scaled for 1280×720 and 1024×600.
  Landscape only; Android 10 (API 29) or newer.</em>
</p>

## Download

- [GitHub releases](https://github.com/kkazakov/cardash-android/releases) — universal APK attached to each release
- [GitHub repository](https://github.com/kkazakov/cardash-android) — source code and issue tracker

Each release attaches `cardash-android-<version>.apk`. The in-app updater checks the public GitHub releases API without blocking the dashboard and hands the APK to Android’s package installer; installation is never silent.

## Screenshots

Flutter-rendered with sample apps, media and vehicle data. `home-16.png` and `settings-hub-compact.png` show the compact 1024×600 layout; the rest are 1280×800.

| Home · dark | Home · light |
|---|---|
| ![CarDash dark home](docs/screenshots/home-dark.png) | ![CarDash light home](docs/screenshots/home-light.png) |

### Compact 1024×600 Layouts

| 16-button Home (4×4 dense tiles) | Settings Hub |
|---|---|
| ![CarDash 16-button home](docs/screenshots/home-16.png) | ![Compact Settings hub](docs/screenshots/settings-hub-compact.png) |

### Settings Hub and Detail Screens

| Settings Hub | General |
|---|---|
| ![Settings hub](docs/screenshots/settings-hub.png) | ![General settings](docs/screenshots/settings-general.png) |

| Car data (OBD-II, speed, temperature) | Media access |
|---|---|
| ![Car data](docs/screenshots/settings-car-data.png) | ![Media settings](docs/screenshots/settings-media.png) |

| Security | Updates |
|---|---|
| ![Security settings](docs/screenshots/settings-security.png) | ![Updates settings](docs/screenshots/settings-updates.png) |

| Home buttons editor | Pinned app icon picker |
|---|---|
| ![Home button editor](docs/screenshots/settings-home-buttons.png) | ![Pinned app icon picker](docs/screenshots/pinned-app-style.png) |

### Apps, Overlays, PIN and Night Mode

| All Apps App Deck | App Picker overlay |
|---|---|
| ![All apps](docs/screenshots/all-apps.png) | ![App picker](docs/screenshots/app-picker.png) |

| OBD-II adapter picker | Pinned app menu |
|---|---|
| ![Bluetooth picker](docs/screenshots/bluetooth-picker.png) | ![Pinned app menu](docs/screenshots/pinned-app-menu.png) |

| Cold-start PIN lock | PIN setup |
|---|---|
| ![PIN lock](docs/screenshots/pin-lock.png) | ![PIN setup](docs/screenshots/pin-setup.png) |

**Night screen:**

![Night screen](docs/screenshots/night-mode.png)

## Features

- **Cockpit Home** — hero clock with hairline date divider and temperature capsule, capsule Wi-Fi/battery status pill, and a dedicated **Settings** capsule with an accent icon badge and yellow update dot.
- **Speed Pod** — clean `100 sp` digital readout with subtle ambient top glow and glowing source pill. OBD-II mode adds a 16-segment throttle bar; GPS mode keeps only the readout. The pod is hidden when speed is turned off.
- **Media Deck** — radial-lit tonal cover tile, live playback indicator dot with title/artist (marquee scrolls only while playing), sculpted circular previous / play-pause / next transport keys, bold `10 dp` volume fader with circular `−`/`+` steps, mute toggle, and the current percentage (`64%?` while a car unit has not confirmed a write). Long-pressing the volume label or track shows the raw volume diagnostics.
- **Launch Deck** — adaptive top-lit raised tiles with specular top rims and subtle category top-wash for Navigation, Music, Radio, pinned apps and All apps; tonal squircle icon plates let shortcuts scan quickly, and labels live inside the tiles and scale down instead of truncating with an ellipsis. Layouts adapt from `2×2` hero tiles through the `2×3` horizontal pilot grid to `4×4` dense tiles for the 16-button maximum, including at 1024×600.
- **OBD-II car data** — optional Bluetooth Classic ELM327 adapter, read-only. The Car data panel shows adapter status, a full-screen paired-device picker (phones/headsets hidden unless **Show all paired devices** is tapped), speed and temperature switches and source selectors (`OBD-II` / `GPS`, `OBD-II` / `Weather`). The adapter connection stays alive while CarDash is backgrounded so navigation switches do not drop speed to GPS.
- **Speed and temperature sources** — OBD-II is preferred when connected and fresh; GPS speed and Open-Meteo weather are fallbacks. Enabling GPS speed or weather asks for location at that moment, never on resume. Temperature turns red below `3°C` as an ice warning.
- **Settings Hub** — five large tiles with distinct category tones (**General** accent, **Media** violet, **Car data** sky, **Security** rose, **Updates** amber), each opening a dedicated panel with large switches and segmented controls. General covers theme (Light / Dark / Auto with editable night window), six accent colors, keep-awake, battery visibility, the Home-buttons editor and the default-home role. Security covers the optional cold-start PIN; Updates shows the non-blocking release check.
- **Subpage header + status ribbon** — every subpage places a raised capsule `Back` button next to the title, with full-width content below and a pill-shaped top-right clock/speed/temperature ribbon.
- **All Apps App Deck** — pill-search 3-column cards with `On Home` capsule pills for pinned or assigned apps; tap to launch, long-press to pin.
- **Full-screen overlays** — the App Picker (3-column), Pinned App menu (Rename / Change icon / Remove), icon picker and Bluetooth device picker replace small phone bottom sheets.
- **Pinned apps** — add up to 16 total buttons including All apps; long-press a pinned tile for Rename, Change icon or Remove. Fixed slots show stylized icons; pinned apps default to their own icon.
- **Music equalizer** — the Music tile shows an animated three-bar equalizer only while another app reports active playback; CarDash ignores any stale session owned by its own package.
- **PIN protection** — optional four-digit PIN stored as a salted PBKDF2 hash in Keystore-backed storage. Requested only when the launcher process cold-starts; never re-locks on resume, screen-off, or app switches.
- **Night mode** — long-press empty Home background for a pure-black screen with a very dim `216 sp` clock, date, temperature and dismiss hint; tap anywhere to return.
- **Themes and accents** — Obsidian dark (neutral graphite) and Ceramic light (architectural porcelain) themes with `1 dp` machined hairlines, top-edge specular rims on raised surfaces, a `1.12×` interface type scale with an 18 sp minimum caption on compact layouts, and crisp accent signals **Mint** (default), **Sky**, **Amber**, **Rose**, **Violet**, **Teal**.
- **Keep screen awake** — on by default through the Settings switch; no wake-lock permission.
- **Updates** — public GitHub release check with a yellow badge on the Settings button and an Updates panel; never installs silently.
- **Standard Android home role** — no overlay, kiosk or root. CarDash also runs as a normal app without the HOME role.

## Requirements

- Flutter 3.47.8 / Dart 3.13.7 (or compatible newer stable)
- Android SDK 36 / build-tools 36, JDK 21 for Gradle
- Android 10 (API 29) or newer tablet in landscape
- Optional: Bluetooth Classic ELM327 adapter paired in Android Bluetooth settings
- Optional: location access for GPS speed or the Open-Meteo weather fallback

```bash
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk
export ANDROID_HOME=/opt/android-sdk
export PATH="$ANDROID_HOME/platform-tools:$PATH"
```

## Quick start

```bash
flutter pub get
./tool/check.sh

# Boot the prepared 10.1" 1280×800 Android 15 tablet (headless)
./tool/emulator.sh 35

# Build, install, and make CarDash the HOME app
./tool/install.sh debug
```

## Using CarDash

| Action | Result |
|---|---|
| Tap Navigation / Music / Radio | Open the assigned app full-screen |
| Tap an unassigned fixed slot | Open the full-screen app picker |
| Long-press Navigation / Music / Radio | Change its assigned app |
| Long-press a pinned app | Rename, Change icon or Remove |
| Tap **Settings** | Open the Settings Hub |
| Long-press empty Home background | Enter night mode; tap anywhere to return |
| Tap play/pause on the media deck | Pause/resume the active media session |
| Tap previous/next | Send media previous/next keys |
| Volume `−` / `+` / slider / mute icon | Adjust media volume or mute |
| Long-press **Volume** label or slider | Show/hide raw volume diagnostics |
| Settings → General | Theme, night window, accent, keep-awake, battery, Home buttons, default home |
| Settings → Media | Notification-access status and grant action; active session readout |
| Settings → Car data | OBD-II adapter picker, speed and temperature switches/sources |
| Settings → Security | Set, change or remove the cold-start PIN |
| Settings → Updates | Check for updates, download/install or open the release page |
| All apps | Search apps; tap to launch; long-press to pin to Home |

Hardware volume keys adjust `STREAM_MUSIC` while CarDash is in the foreground unless the unit reports fixed hardware volume; FYT/Syu units use the vendor master-volume module, and the UI waits through a 1.6 s settle window before marking an unconfirmed level with `?`.

## Configuration and privacy

- Settings are stored through `SettingsRepository` in `SharedPreferences`; the PIN hash lives in `flutter_secure_storage`.
- **Permissions:** `QUERY_ALL_PACKAGES` (launcher app list), network access (weather and release check), location (GPS speed / weather fallback; requested only on explicit enable), Bluetooth (paired OBD-II adapter), install packages (opening the downloaded release APK), and notification-listener access scoped to media-session title/progress. CarDash never reads notification content and stores no coordinates.
- **No telemetry, no accounts, no mandatory onboarding.** The rolling fuel-economy estimate was removed in 1.2.10; only speed and throttle are shown.

## Project layout

```
lib/
  app.dart / main.dart          providers, lifecycle, theme wiring
  core/theme/                   Obsidian/Ceramic AppColors tokens + surface helpers, AccentChoice, AppTheme, LayoutScale
  core/widgets/                 CockpitPanel, CockpitButton, CockpitSwitch,
                                CockpitSegmented, StatusRibbon, SubpageShell,
                                SubpageHeader, AppChip, overlay helper
  data/models, services, repos  models, native bridges, SettingsRepository
  features/home/                HomeScreen, controllers, cockpit widgets
  features/settings/            SettingsHubScreen + General/HomeButtons/Media/
                                CarData/BluetoothPicker/Security/Updates
  features/apps/                AllAppsScreen, AppPickerSheet
  features/lock/                LockScreen, PinSetupScreen, PinPad, LockController
android/app/src/main/kotlin/    MainActivity, LauncherBridge, SystemBridge,
                                SyuVolumeBridge, TelemetryBridge, ObdService,
                                MediaBridge, CardashNotificationListener
tool/                           check.sh, emulator.sh, install.sh
docs/                           implementation plan, OBD notes, screenshots, redesign archive
```

## Checks

```bash
export PATH="$HOME/.local/cardash-toolchain/flutter/bin:$PATH" # this machine
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed lib test
```

The suite covers controllers, source selection, OBD device filtering and retries, PIN hashing, updates, theme persistence, all cockpit widgets, full Settings navigation, Bluetooth/App picker overlays, and an overflow matrix across `1280×800`, `1280×720`, and `1024×600` with both 6 and 16 Home buttons plus every settings screen at 1024×600.

