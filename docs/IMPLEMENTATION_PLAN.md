# CarDash implementation plan

_Last updated: 2026-12-16_

## 1. Current product

CarDash is a Flutter/Dart Android **home-screen launcher** for a landscape car tablet. The **Obsidian & Ceramic** visual refresh evolves the Mica cockpit with neutral graphite (Obsidian dark) and architectural porcelain (Ceramic light) surfaces, `1 dp` machined hairlines, top-edge specular rims on raised surfaces, capsule utility chrome, a 16-segment OBD-II throttle meter, and category-coded Settings Hub tiles while preserving the proven cockpit layout and `1.12×` typography:

- **Home cockpit**: one page, no app bar, no dock, no pages. Full-width top bar with an `84 sp` clock, subtle vertical date divider + capsule temperature tag, capsule Wi-Fi/battery status pill and a standalone **Settings** capsule button (with accent icon badge and yellow update dot). Left instrument column: clean **Speed Pod** (`100 sp` readout with subtle ambient top glow, glowing source pill and optional 16-segment OBD-II throttle bar; no gauge arc or GPS caption) and **Media Deck** (radial-lit cover tile, live playback indicator dot, now-playing title/artist, sculpted circular previous/play-pause/next, `10 dp` volume fader with circular `−`/`+`, mute toggle, diagnostics long-press, fixed-volume banner and unconfirmed `%?`). Right **Launch Deck**: adaptive `2×2`, `2×3` pilot, `3×3` mini, `4×3` vertical or `4×4` dense top-lit tiles with specular rims and subtle category top-wash for up to 16 buttons including All apps; fixed slots use bordered tonal squircle icon plates.
- **Shared subpage shell**: `SubpageHeader` places a raised capsule `Back` button beside the title/subtitle with a centered optional pill search slot and pill top-right **StatusRibbon** (time, optional speed and temperature); the body spans the full content width below (no left rail).
- **Settings Hub**: five raised tiles with distinct category tones (General accent, Media violet, Car data sky, Security rose, Updates amber), subtle corner glow and low-opacity glyph watermarks. Each opens a dedicated panel:
  - **General**: Light/Dark/Auto theme cards + Auto schedule pills, accent color circles, keep-awake switch, battery switch, Home-buttons editor, default-home role.
  - **Media**: notification access state, grant/open action, active media-session readout.
  - **Car data**: OBD-II adapter panel with full-screen paired-device picker, speed switch + preview + OBD-II/GPS source, temperature switch + preview + OBD-II/Weather source.
  - **Security**: PIN status and Set/Change/Remove actions opening the split PIN setup flow.
  - **Updates**: version, check/download/install state and release-page action.
- **All Apps App Deck**: searchable 3-column grid of raised cards with `On Home` pills; long-press pins an app.
- **Full-screen overlays**: App Picker (`3`-column), Pinned App menu (Rename / Change icon / Remove), icon picker and Bluetooth device picker use a 16 dp inset panel with hairline edge, dimmed barrier and tonal selection states.
- **PIN lock / setup**: landscape split clock/context + keypad plinth with soft raised keys and `44 sp` digits; cold-start only.
- **Night screen**: pure black, `216 sp` dim clock, date/temp and dismiss hint.
- **Jellyfin removed**: the Jellyfin integration, dashboard, album player, settings, models/services, Kotlin playback service/bridge/reporter, Media3 dependencies and foreground/notification permissions were removed entirely. Music playback is controlled only through the active Android media session.

## 2. Decisions

| Area | Choice |
|---|---|
| Design system | **Obsidian & Ceramic**: neutral graphite dark / architectural porcelain light; Manrope 700 titles with 800 readings; Mint default accent plus Sky/Amber/Rose/Violet/Teal; `LayoutScale` tiers 1.0 / 0.92 / 0.82 for 1280×800, 1280×720, 1024×600 with a 1.12 interface text scale and 18 sp caption floor. |
| Surface & shape | Passive plinths with satin vertical depth and `1 dp` machined hairlines; raised touch surfaces get a top-lit anodized gradient, `1 dp` specular top rim, grounded contact+ambient shadow and optional accent glow; capsule (`999`) geometry for utility pills/Back/search, `16–24 dp` architectural radii for tiles/panels/overlays. |
| Touch & text floors | Base sizes: switches 104×58 dp, action buttons 50–66 dp, settings rows ≥84 dp; larger `1.12×` interface typography; compact text never below 18 sp. |
| Home layout | Fixed left instrument column `492 dp` (464 / 404 scaled); adaptive launch deck fills remaining width; partial rows remain bottom-anchored; labels live inside tiles. |
| Home buttons | `SlotType` has exactly Navigation, Music and Radio app slots + pinned apps + always-last All apps; cap 16 total. |
| Navigation | Every subpage uses `SubpageShell` (header with Back/title/ribbon + full-width body); standalone PIN setup uses a `Back` pill header. |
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
                cockpit_segmented.dart, status_ribbon.dart, subpage_header.dart,
                subpage_shell.dart, brand_dots.dart, app_chip.dart, overlay_sheet.dart,
                pressable.dart, app_icon.dart, app_icon_image.dart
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
| M26 | Mica visual redesign (style only, positions unchanged): Basalt/Mist tokens, hairline surfaces, tonal shortcut plates, sleeker settings/apps/PIN surfaces, compact 1024×600 pass, refreshed screenshot set | Done |
| M27 | Home polish: remove speed gauge ellipse and GPS caption; auto-fit launch tile labels without ellipsis; refresh Home screenshots | Done |
| M28 | Subpage header Back button replaces the left rail; pinned-menu actions fixed and regression-tested | Done |
| M29 | Merge the Mica redesign into `main` and publish CarDash 1.3.0 | Done |
| M30 | CarDash 1.3.1 readability pass: 1.12× interface text scale with an 18 sp caption floor; fit adjustments for Car data header and Accent selector; refreshed screenshots | Done |
| M31 | Sleek modern Obsidian & Ceramic visual refresh (`ui-sleek-modern` branch): neutral graphite/porcelain tokens, top-lit specular rims, capsule utility chrome, 16-segment throttle meter, category-coded Settings Hub tiles, refreshed screenshot set | Done |


## 5. Verification checklist

- [x] `flutter analyze` clean.
- [x] `flutter test` all passing (including 6/16-button Home overflow matrix at 1280×800, 1280×720, 1024×600, Settings compact matrix, overlay pickers, SpeedPod, MediaDeck, LaunchGrid, night screen, Bluetooth picker, PIN/theme/update/controller tests).
- [x] `dart format --output=none --set-exit-if-changed lib test` clean.
- [x] `flutter build apk --debug` succeeds with JDK 21 after removing Jellyfin Kotlin service/bridge/reporter and Media3 dependencies.
- [x] Flutter-rendered screenshots in `docs/screenshots/`: Home dark/light, compact 1024×600 Home (16 buttons) and Settings Hub, Settings Hub/General/Home buttons/Car data/Media/Security/Updates, All Apps, App Picker, Bluetooth picker, pinned menu/icon picker, PIN lock/setup and night screen.
- [x] Fit checks during the redesign pass confirmed All Apps, Home buttons, PIN lock/setup, App Picker, Pinned menu/icon picker and Bluetooth picker render without overflow at 1024×600 and 1280×720.
- [x] Jellyfin Dart code/tests, Kotlin playback service/bridge/reporter, manifest service/permissions, Gradle Media3 dependencies, strings/drawable and docs references removed.
- [x] Universal release APK `1.3.1+33` built with JDK 21 and prepared for GitHub release `v1.3.1`.

## 6. Known limitations and risks

1. **OBD hardware** still requires a real-car test; native ELM327 code compiles and parser/UI/controller logic is unit-tested.
2. **Emulator/real-device visual soak** after the redesign should confirm font rendering, touch targets and vendor firmware behavior on the target head unit; Flutter-rendered screenshots at 1280×800 and 1024×600 confirm layout and assets.
3. **Notification access** is still user-granted and required for other apps’ now-playing title/progress; without it the media deck shows Nothing playing and media keys remain best-effort.
4. **`QUERY_ALL_PACKAGES`** is acceptable for sideloaded launcher distribution but would need policy work for Play distribution.
5. **PIN scope** is launcher cold-start only; it does not protect device data or replace Android keyguard.
6. **16-button density** is the visual trade-off for the single-page launcher; tiles are `~178×160 dp` at 1280×800 and `~140×118 dp` at 1024×600 with 18 sp caption floors and 46 dp minimum transport keys.
7. **Release deployment** still uses the documented debug keystore workflow; no signing/manifest/task-affinity changes were made.
