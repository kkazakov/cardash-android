# CarDash implementation plan

_Last updated: 2026-12-15_

## 1. Current product

CarDash is a Flutter/Dart Android **home-screen launcher** for a landscape car tablet. The **Horizon** redesign replaced the old compact card layout with an automotive-scale cockpit interface:

- **Home cockpit**: one page, no app bar, no dock, no pages. Full-width top bar with an `84 sp` clock, date + framed temperature pill, Wi-Fi/battery status pill and a standalone **Settings** button (with yellow update badge). Left instrument column: digital **Speed Pod** (`100 sp` readout, OBD-II throttle bar or GPS caption) and **Media Deck** (cover chip, now-playing title/artist, previous/play-pause/next, volume fader with `−`/`+`, mute toggle, diagnostics long-press, fixed-volume banner and unconfirmed `%?`). Right **Launch Deck**: adaptive `2×2`, `2×3` pilot, `3×3` with labels below icons, `4×3` vertical or `4×4` dense tiles for up to 16 buttons including All apps.
- **Shared subpage shell**: fixed left **Navigation Spine** (`Back`/`Home` large tiles + 3×3 brand dots), `SubpageHeader` with title/subtitle and framed top-right **StatusRibbon** (time, optional speed and temperature).
- **Settings Hub**: five giant tiles — General, Media, Car data, Security, Updates. Each opens a dedicated high-contrast panel:
  - **General**: Light/Dark/Auto theme cards + Auto schedule pills, accent color circles, keep-awake switch, battery switch, Home-buttons editor, default-home role.
  - **Media**: notification access state, grant/open action, active media-session readout.
  - **Car data**: OBD-II adapter panel with full-screen paired-device picker, speed switch + preview + OBD-II/GPS source, temperature switch + preview + OBD-II/Weather source.
  - **Security**: PIN status and Set/Change/Remove actions opening the split PIN setup flow.
  - **Updates**: version, check/download/install state and release-page action.
- **All Apps App Deck**: searchable 3-column grid with `On Home` pills; long-press pins an app.
- **Full-screen overlays**: App Picker (`3`-column), Pinned App menu (Rename / Change icon / Remove), icon picker and Bluetooth device picker use a 16 dp inset full-screen panel with dimmed barrier.
- **PIN lock / setup**: landscape split clock/context + keypad plinth with `~126 dp` keys and `54 sp` digits; cold-start only.
- **Night screen**: pure black, `216 sp` dim clock, date/temp and dismiss hint.
- **Jellyfin removed**: the Jellyfin integration, dashboard, album player, settings, models/services, Kotlin playback service/bridge/reporter, Media3 dependencies and foreground/notification permissions were removed entirely. Music playback is controlled only through the active Android media session.

## 2. Decisions

| Area | Choice |
|---|---|
| Design system | Graphite dark / ice light; flat instruments, satin touch surfaces, centered digital speed; Manrope Bold labels and ExtraBold readings; Mint default accent plus Sky/Amber/Rose/Violet/Teal. `LayoutScale` tiers 1.0 / 0.92 / 0.80 for 1280×800, 1280×720, 1024×600 with a 16 sp caption floor before fitting. |
| Touch & text floors | Base sizes: primary controls 68–112 dp; driving text ≥22 sp; hero values 84–216 sp. Raised controls use a brighter edge and a subtle directional finish. |
| Home layout | Fixed left instrument column `500 dp` (472 / 416 scaled); adaptive launch deck fills remaining width; partial rows remain bottom-anchored; labels live inside tiles. |
| Home buttons | `SlotType` has exactly Navigation, Music and Radio app slots + pinned apps + always-last All apps; cap 16 total. |
| Navigation | Every subpage uses `SubpageShell` (spine + header + ribbon); standalone PIN setup uses a `Back` pill header. |
| Media source | System `MediaSession` only (`SystemController` + `MediaBridge` read-only metadata). CarDash never publishes its own session or foreground playback service. |
| Volume | FYT/Syu vendor module when present, then Android stream absolute/relative writes and fixed-volume detection; UI settle window 1.6 s; diagnostics long-press. |
| OBD | Bluetooth Classic SPP, bonded-only, read-only, serialized `cardash-bluetooth` worker, background connection retention, bounded retries (3 attempts / 12 s watchdog), picker hides unlikely devices until Show all. |
| Speed/temp | OBD-II preferred when fresh; GPS and Open-Meteo weather fallbacks; permission only on explicit enable; temperature <3°C red ice warning. |
| PIN | Four digits, salted PBKDF2 hash in secure storage, cold start only. |
| Updates | Non-blocking public GitHub release check; trusted APK asset downloaded and opened in Android installer; never silent; yellow dot on Settings button. |
| Settings persistence | All preferences through `SettingsRepository`; no ad-hoc SharedPreferences keys in widgets. |
| Permissions | `QUERY_ALL_PACKAGES`, network, location, Bluetooth, install-packages, notification-listener access for media-session metadata. No foreground-service or `POST_NOTIFICATIONS` permission. |
| Night mode | Full-screen black overlay; tap anywhere dismisses; no brightness/wake-lock change. |
| Performance | No blur layers or continuous decorative animation; only press-scale feedback, the playing equalizer and marquee while playing. |

## 3. Architecture

```
lib/
  main.dart / app.dart
    providers: ThemeController, DisplayController, LauncherController,
               SystemController, ObdController, GpsSpeedController,
               WeatherController, TelemetrySettingsController,
               UpdateController, LockController
  core/
    theme/      app_colors.dart, accent_choice.dart, app_theme.dart, layout_scale.dart,
                theme_controller.dart, theme_preference.dart
    widgets/    cockpit_panel.dart, cockpit_button.dart, cockpit_switch.dart,
                cockpit_segmented.dart, navigation_spine.dart, status_ribbon.dart,
                subpage_header.dart, subpage_shell.dart, brand_dots.dart, app_chip.dart,
                overlay_sheet.dart, pressable.dart, app_icon.dart, app_icon_image.dart
  data/
    models/     AppEntry, SlotType, SlotAssignment, SystemStatus/VolumeInfo, MediaPlayback,
                ObdState, GpsSpeed, LocationReading, BluetoothDeviceInfo/PowerState,
                UpdateInfo, System models
    services/   NativeBridge (LauncherPlatform), TelemetryBridge (TelemetryPlatform),
                WeatherService, UpdateService, PinService, SecureStore
    repositories/settings_repository.dart
  features/
    home/       home_screen.dart, launcher_controller.dart, system_controller.dart,
                obd_controller.dart, gps_speed_controller.dart, weather_controller.dart,
                telemetry_settings_controller.dart, home_media_state.dart,
                pinned_app_actions.dart, style_icon_choices.dart
      widgets/  clock_bar.dart, status_cluster.dart, speed_pod.dart, media_deck.dart,
                launch_grid.dart, launch_tile.dart, music_equalizer.dart, marquee_text.dart,
                home_hint.dart, night_mode_overlay.dart
    settings/   settings_hub_screen.dart, general_settings_screen.dart,
                home_buttons_screen.dart, media_settings_screen.dart,
                car_data_screen.dart, bluetooth_picker_sheet.dart,
                security_settings_screen.dart, updates_settings_screen.dart,
                settings_widgets.dart, update_controller.dart
    apps/       all_apps_screen.dart, app_picker_sheet.dart
    lock/       lock_screen.dart, pin_setup_screen.dart, pin_pad.dart, lock_controller.dart
android/app/src/main/kotlin/com/wasp/cardash_launcher/
    MainActivity, LauncherBridge, SystemBridge, SyuVolumeBridge, TelemetryBridge,
    ObdService, MediaBridge, CardashNotificationListener
```

## 4. Milestones

| # | Milestone | State |
|---|---|---|
| M0–M23 | Earlier launcher milestones (see git history) | Done |
| M24 | Jellyfin 1.2.0 integration | Removed in M25 |
| M25 | Horizon redesign + complete Jellyfin removal: tokens, shell, Home cockpit, Settings Hub/detail screens, App Deck/overlays, split PIN/night, responsive matrix, tests, screenshots | Done |

## 5. Verification checklist

- [x] `flutter analyze` clean.
- [x] `flutter test` all passing (including 6/16-button Home overflow matrix at 1280×800, 1280×720, 1024×600, Settings compact matrix, overlay pickers, SpeedPod, MediaDeck, LaunchGrid, night screen, Bluetooth picker, PIN/theme/update/controller tests).
- [x] `dart format --output=none --set-exit-if-changed lib test` clean.
- [x] `flutter build apk --debug` succeeds with JDK 21 after removing Jellyfin Kotlin service/bridge/reporter and Media3 dependencies.
- [x] Flutter-rendered screenshots in `docs/screenshots/`: compact 1024×600 Home with 16 buttons; 1280×800 Home dark/light and seven-button grid, Settings Hub/General/Home buttons/Car data/Media/Security/Updates, All apps, app and Bluetooth pickers, pinned menu and icon picker, PIN lock/setup and night screen.
- [x] Jellyfin Dart code/tests, Kotlin playback service/bridge/reporter, manifest service/permissions, Gradle Media3 dependencies, strings/drawable and docs references removed.
- [ ] Release APK build and emulator/physical-device soak (release checklist).

## 6. Known limitations and risks

1. **OBD hardware** still requires a real-car test; native ELM327 code compiles and parser/UI/controller logic is unit-tested.
2. **Emulator/real-device visual soak** after the redesign should confirm font rendering, touch targets and vendor firmware behavior on the target head unit; golden widget renders at 1280×800 confirm layout and assets.
3. **Notification access** is still user-granted and required for other apps’ now-playing title/progress; without it the media deck shows Nothing playing and media keys remain best-effort.
4. **`QUERY_ALL_PACKAGES`** is acceptable for sideloaded launcher distribution but would need policy work for Play distribution.
5. **PIN scope** is launcher cold-start only; it does not protect device data or replace Android keyguard.
6. **16-button density** is the visual trade-off for the single-page launcher; tiles are still `~177×160 dp` at 1280×800 and scale cleanly.
7. **Release deployment** still uses the documented debug keystore workflow; no signing/manifest/task-affinity changes were made.
