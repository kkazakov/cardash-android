# CarDash — 10-Inch Tablet UI Redesign Plan

> **Status:** Proposal for approval (planning branch `ui-redesign-plan` — no application code has been modified).  
> **Target hardware:** 10-inch landscape dashboard tablets at `1280×800` (~150 ppi), with responsive scaling down to `1280×720` and `1024×600`.  
> **Viewing condition:** Driver glance distance (~65–80 cm / arm's length), vibration/bumps, daylight glare and night driving.

---

## 1. Executive Summary & Audit of Current Pain Points

The current CarDash UI was scaled like a desktop/phone-class Material interface: fine 11–14 sp labels, faint muted grays, low-contrast circular icon buttons, and a narrow single-column Settings scroll view. At arm's length on a 10-inch car tablet, this makes text hard to read while driving and small controls frustrating to tap accurately.

| Driver-reported problem | Exact current implementation in code | Root cause | Redesign fix |
|---|---|---|---|
| **Back button is barely pressable** | Duplicate 83×83 dp bare circles in `settings_screen.dart:61`, `all_apps_screen.dart:244`, `pin_setup_screen.dart:231`, `jellyfin_back_button.dart:17` (and older 44–56 dp layouts); thin 1 dp `colors.border`, flat `colors.surface`, no text label | Low visual figure-ground separation + icon-only target blends into canvas; duplicated across 4 files | Unified `CarDashBackButton` (`lib/core/widgets/cardash_back_button.dart`): **152×76 dp labeled pill** (`← Back` / `← Albums`), `surfaceStrong` fill, 2 dp `borderStrong` stroke, 32 dp arrow + 24 sp bold label |
| **Top-right corner bar is barely visible** | `StatusCluster` (`status_cluster.dart:33`) uses 13–14 sp battery text and 18–20 dp icons; `JellyfinStatusStrip` (`jellyfin_status_strip.dart:91`) has **no background/border**, 14–16 sp metrics (`labelLarge`), 18 dp icons, and a **42×42 dp** Home circle | Unframed 14 sp text disappears against dark/light gradients at 70 cm; 42 dp Home button is well under automotive minimum (64 dp) | Framed **68 dp tall** status pill with 23–26 sp tabular figures, 24–26 dp icons, vertical dividers; separated **68 dp tall labeled `Home` pill** (`140×68 dp`) shared across Settings, All apps, and Jellyfin |
| **Settings button is hard to press** | `status_cluster.dart:64` embeds a **30×30 dp** (28×28 dp compact) gear circle inside the non-interactive Wi-Fi/battery pill | 900 dp² touch target (~5 mm wide on a 10" screen) — virtually impossible to hit while driving without tapping adjacent dead space | Extract Settings out of `StatusCluster` into its own **168×68 dp labeled pill** (`⚙ Settings`) with 2 dp border, 28 dp icon, 22 sp bold text, and a 14 dp yellow update badge (**12.6× larger hit area**) |
| **Settings screen is tiny** | `settings_screen.dart:54` puts all 8 sections into one vertically scrolling 980 dp list with 12–16 sp text (`bodySmall` 12 sp, `bodyLarge` 16 sp), default Material `Switch`, tiny 30 dp accent dots, and bare `TextButton`s (`Choose`, `Find`, `Allow`) | Phone-style single-column scroll forces long scrolling while parked/driving and wastes 10-inch landscape width; 12 sp descriptions are illegible | Full **two-pane landscape Settings** (`332 dp` category rail on left with 82 dp tall touch rows + wide right detail pane), **22–25 sp titles**, **17–19 sp descriptions**, **70×40 dp switches**, **52 dp labeled accent swatches**, and **54–56 dp pill action buttons** |
| **Information on the main screen is tiny & compressed** | `clock_block.dart` date is 16 sp and temperature is **14 sp**; `obd_card.dart` / `gps_speed_card.dart` speed is 46 sp with 10–12 sp headers; `volume_card.dart` song title is **12 sp** (`11 sp` compact!) and −/Mute/+ buttons are 40 dp tall; `shortcut_tile.dart` titles drop to **12–16 sp** and subtitles to **10–12 sp** | Severe typographic undersizing + huge empty dead zone between the top-left clock and bottom-left cards; floating labels below square tiles waste height | **Cockpit Instrument Layout**: 88 sp clock + 23 sp date + 20 sp temperature badge; **80 sp** speed card; redesigned media card with **104 dp** play/pause ring, **25 sp** song title + **19 sp** artist, **32 sp** volume %, **12 dp** fat slider track, and **60 dp** −/Mute/+ buttons; integrated full-height shortcut tiles with **24 sp** labels (19 sp in 16-tile dense mode) |

---

## 2. Visual Mockup Gallery

All mockups are rendered at the exact target tablet resolution (`1280×800`, 1:1 logical pixels) using CarDash's bundled **Manrope** variable typeface and existing Lucide SVG icon set.

### Ergonomic Comparison (Before vs. After)

![Before vs After Driving Ergonomics](docs/redesign/mockups/12-ergonomics-before-after.png)

### Home Screen — Dark, Light, and 16-Button Dense Stress Test

| Dark Theme (Default Cockpit + OBD-II + Active Jellyfin) | Light Theme (Daylight High-Contrast) |
|---|---|
| ![Home Dark](docs/redesign/mockups/01-home-dark.png) | ![Home Light](docs/redesign/mockups/02-home-light.png) |

**16-Button Maximum Capacity + GPS Speed + Sub-3°C Ice Warning (Blue Accent):**

![Home 16-Button Dense](docs/redesign/mockups/03-home-16-dense.png)

### Settings — Two-Pane Tablet Split

| General (Dark) | Jellyfin (Light) |
|---|---|
| ![Settings General](docs/redesign/mockups/04-settings-general.png) | ![Settings Jellyfin Light](docs/redesign/mockups/05-settings-jellyfin-light.png) |

**Car Data (Consolidated OBD-II, Speed & Temperature):**

![Settings Car Data](docs/redesign/mockups/06-settings-car-data.png)

### Jellyfin — Library Dashboard & Album Player

| Jellyfin Dashboard | Jellyfin Album Page |
|---|---|
| ![Jellyfin Dashboard](docs/redesign/mockups/07-jellyfin-dashboard.png) | ![Jellyfin Album](docs/redesign/mockups/08-jellyfin-album.png) |

### All Apps, App Picker Modal, and PIN Lock

| All Apps | App Picker Modal (2-Column Tablet Sheet) |
|---|---|
| ![All Apps](docs/redesign/mockups/09-all-apps.png) | ![App Picker Modal](docs/redesign/mockups/11-app-picker-modal.png) |

**Cold-Start PIN Lock (Two-Column Landscape Split):**

![PIN Lock](docs/redesign/mockups/10-pin-lock.png)

---

## 3. Core Design System Changes

### 3.1 Automotive Touch & Readability Floors

Every screen and component in CarDash must enforce these non-negotiable floors on `1280×800` (with a `0.85×` compact scale factor only when `height < 680 || width < 1080`, i.e., `1024×600`):

- **Minimum primary touch target:** `64×64 dp` (navigation/transport controls `68–86 dp`; absolute minimum for secondary inline controls `52 dp` tall).
- **Minimum readable text on driving screens (Home, Jellyfin, All apps):** **`18 sp`** for primary/secondary metadata (exception: dense 16-button tile subtitle may drop to `15 sp` semibold). Zero `10–14 sp` text anywhere on Home or Jellyfin.
- **Minimum readable text on parked screens (Settings, Modals):** **`17 sp`** for helper/description copy, **`20–24 sp`** for row titles and buttons.
- **Contrast floor:** `ink` vs `surface` ≥ `12:1`; `inkMuted` vs `surface` ≥ `7:1` (WCAG AAA for glare resistance).
- **Zero decorative blur or continuous animations:** Preserves performance on older Android 10 head units and respects `AGENTS.md` rules (only explicit press scale `110 ms` and active music equalizer remain).

### 3.2 Color Tokens (`lib/core/theme/app_colors.dart`)

Keep CarDash's warm-neutral identity and all 6 `AccentChoice` options (`Green`, `Blue`, `Amber`, `Rose`, `Violet`, `Teal`), but **increase contrast on muted ink and borders** and add one new token `borderStrong` for interactive controls so buttons visibly separate from passive cards.

| Token | Current Dark | New Dark | Current Light | New Light | Purpose |
|---|---|---|---|---|---|
| `canvas` | `#0B0F0C` | `#0A0D0B` | `#F2F1EC` | `#EEEDE7` | Background canvas |
| `canvasDeep` | `#070A08` | `#060807` | `#E8E8E0` | `#E4E3DA` | Gradient end |
| `surface` | `#151A15` | `#151A17` | `#FBFBF8` | `#FAF9F5` | Passive cards |
| `surfaceStrong` | `#1B211A` | `#1E2420` | `#FFFFFF` | `#FFFFFF` | Interactive buttons, inputs, pills |
| `ink` | `#F1F3EC` | `#F5F7F2` | `#131711` | `#111510` | Primary text (≥14:1 contrast) |
| `inkMuted` | `#9AA294` | **`#B4BDB0`** | `#646A60` | **`#4B5248`** | Secondary text (lifted from ~5.5:1 to ≥7.5:1) |
| `inkFaint` | `#6F776C` | **`#7E887B`** | `#8B9188` | **`#6E766B`** | Disabled/placeholder text only (never used for driving info) |
| `border` | `#293026` | **`#2D352E`** | `#DDDCD4` | **`#CFCFC5`** | Passive card stroke (`1.5 dp`) |
| **`borderStrong` (new)** | — | **`#3C473E`** | — | **`#B8B8AC`** | Interactive pill/button stroke (`2.0 dp`) |
| `danger` | `#E08A76` | **`#F08070`** | `#A74736` | **`#B33827`** | Ice warning (<3°C), destructive actions |
| `warning` | `#FFC928` | **`#FFD042`** | `#D89B00` | **`#C98A00`** | Update indicator dot |

*(Accent tint blending in `AppColors.darkFor(accent)` is preserved and extended to `borderStrong`.)*

### 3.3 Typography Scale (`lib/core/theme/app_theme.dart`)

Keep **Manrope** (`assets/fonts/Manrope-wght.ttf`) with `FontFeature.tabularFigures()` on every numeric value (clock, speed, volume %, battery %, temperature, track timers). Scale the entire `TextTheme` upward by `+25% to +55%` and increase weights slightly so thin strokes never wash out in sunlight:

| Role | Current (`app_theme.dart`) | Proposed (`1280×800`) | Compact (`1024×600`) | Usage |
|---|---|---|---|---|
| `displayLarge` | 68 sp / w600 | **88 sp / w700** (`-3.2` tracking) | 72 sp | Home & PIN hero clock |
| `displayMedium` | 52 sp / w600 | **80 sp / w700** (`-2.8` tracking) | 64 sp | Home speed km/h readout |
| `displaySmall` | 42 sp / w600 | **48 sp / w700** | 40 sp | Quick Connect code, large metrics |
| `headlineLarge` | 34 sp / w600 | **38 sp / w700** (`-0.8` tracking) | 32 sp | Subpage titles (Settings, Jellyfin, All apps) |
| `headlineMedium` | 28 sp / w600 | **34 sp / w700** | 28 sp | Album now-playing track title, modal title |
| `headlineSmall` | 24 sp / w600 | **28 sp / w700** | 24 sp | Volume %, section headers |
| `titleLarge` | 20 sp / w600 | **24 sp / w700** | 20 sp | Tile titles, settings card titles, Back pill |
| `titleMedium` | 16 sp / w600 | **22 sp / w700** | 18 sp | Settings row titles, track names, nav rail labels |
| `titleSmall` | 14 sp / w600 | **20 sp / w600** | 17 sp | Pill button text, temperature chip, segmented controls |
| `bodyLarge` | 16 sp / w400 | **19 sp / w500** | 16 sp | Artist names, tile subtitles, status values |
| `bodyMedium` | 14 sp / w400 | **18 sp / w500** | 15 sp | Settings helper descriptions, subpage subtitles |
| `bodySmall` | 12 sp / w400 | **16 sp / w500** | 14 sp | Dense 16-tile subtitles, tertiary badges (hard floor) |
| `labelLarge` | 14 sp / w600 | **20 sp / w700** | 17 sp | Primary CTA pills, tabs |
| `labelMedium` | 12 sp / w500 | **17 sp / w600** | 15 sp | Status badges (`OBD-II · Live`, `Pinned`) |

### 3.4 New Shared Chrome Components (`lib/core/widgets/`)

Replace all ad-hoc header, back-button, and status-strip code with three shared widgets so every subpage has identical muscle memory and hit targets:

1. **`CarDashBackButton`** (`lib/core/widgets/cardash_back_button.dart`)
   - Replaces: `_BackButton` in `all_apps_screen.dart`, inline circle in `settings_screen.dart`, inline circle in `pin_setup_screen.dart`, and `JellyfinBackButton` in `jellyfin_back_button.dart`.
   - Spec: `height: 76` (`64` compact), `minWidth: 148`, `borderRadius: 999`, `color: colors.surfaceStrong`, `border: 2.0 dp colors.borderStrong`, `arrow-left.svg` (`32 dp`) + configurable label (`'Back'` default, `'Albums'` on `JellyfinAlbumScreen`) in `24 sp` bold.
2. **`SubpageStatusStrip`** (`lib/core/widgets/subpage_status_strip.dart`)
   - Replaces and upgrades `JellyfinStatusStrip`, now rendered on **Settings**, **All apps** (without redundant Home button or with optional Home), **Jellyfin Dashboard**, and **Jellyfin Album**.
   - Spec:
     - Telemetry pill: `height: 68` (`58` compact), horizontal padding `22 dp`, `colors.surface`, `1.5 dp` `colors.border`, `borderRadius: 999`. Contains `time` (`26 sp` bold tabular) `|` `gauge` (`24 dp` accent) + `speed` (`24 sp` bold) + `km/h` (`16 sp` muted) `|` `thermometer` (`24 dp`) + `temp` (`24 sp` bold; turns `colors.danger` below `3°C`).
     - Separated Home pill (`showHome: true`): `height: 68`, padding `18/22 dp`, `colors.surfaceStrong`, `2.0 dp` `colors.borderStrong`, `home.svg` (`28 dp`) + `'Home'` (`22 sp` bold). Pops to first route.
3. **`SubpageHeader`** (`lib/core/widgets/subpage_header.dart`)
   - Standard `78 dp` row: `[CarDashBackButton] + 20 dp + [Title (38 sp) / Subtitle (18 sp)] + Spacer + [optional middle slot like Search] + [SubpageStatusStrip]`.

---

## 4. Detailed Element-by-Element Refactoring Plan

### 4.1 Home Screen (`lib/features/home/`)

**Layout structure (`home_screen.dart`):**
- Outer `SafeArea` minimum padding: `fromLTRB(34, 24, 34, 28)` (`fromLTRB(22, 16, 22, 18)` when compact `1024×600`).
- **Top header bar (`102 dp` height):**
  - Left: `ClockBlock` refactored to **horizontal baseline/center pairing** instead of a tall narrow stack, freeing ~80 dp of vertical space for the instrument column.
  - Right: `StatusCluster` (passive Wi-Fi + battery pill) + **14 dp gap** + standalone **Settings pill button**.
- **Main body (`Expanded`, `24 dp` horizontal gap):**
  - **Left Instrument Column (`472 dp` fixed/clamped `410–490 dp`, or `444 dp` in dense 16-button mode):**
    - Removes the old `mainAxisAlignment: MainAxisAlignment.end` + `shortcutLabelAllowance` bottom inset hack that left a huge empty void below the clock.
    - Top: `ObdCard` or `GpsSpeedCard` (when `speedEnabled` and data available).
    - Bottom (`Expanded`): `VolumeCard` expands cleanly to fill the remaining column height so the top edge of the Speed card aligns with the top row of shortcut tiles and the bottom edge of the Media card aligns flush with the bottom row of shortcut tiles.
    - When speed is hidden, `VolumeCard` stretches comfortably or aligns bottom with generous breathing room (never cramped).
  - **Right Shortcut Grid (`Expanded`):**
    - Uses structured responsive grid geometry instead of free-floating `Wrap` with external bottom labels.
    - All existing behaviors preserved: long-press empty canvas → `NightModeOverlay`, long-press fixed app slot → `showAppPicker`, long-press pinned app → `showPinnedAppMenu`, Jellyfin has no long-press, `HomeHint` 10-minute onboarding rule unchanged, first-run launcher snackbar unchanged.

**Element specs:**

1. **`ClockBlock` (`lib/features/home/widgets/clock_block.dart`)**
   - Clock: `88 sp` w700 tabular (`-3.2` letterSpacing), `height: 0.92` (was `72 sp`).
   - Date + temperature sit immediately to the right of the clock (`26 dp` gap) in a two-row column:
     - Row 1: `9 dp` accent dot + `23 sp` w600 `colors.inkMuted` date (`EEEE, d MMM` or `EEEE, d MMMM` with ellipsis).
     - Row 2 (when `temperatureText != null`): **Temperature pill chip** (`padding: 5×15 dp`, `borderRadius: 999`, `1.5 dp` border, `thermometer.svg` `20 dp` + `20 sp` w700 tabular text). When `temperatureAlert` (`< 3°C`): `danger` border, `danger` 16% fill, `danger` icon & text — unmistakable black-ice warning while driving.

2. **`StatusCluster` + Dedicated Settings Pill (`lib/features/home/widgets/status_cluster.dart`)**
   - Split into two sibling pills separated by `14 dp` so passive telemetry never competes with the Settings tap target:
     - **Status pill:** `height: 68 dp`, `padding: 0 22 dp`, `colors.surface`, `1.5 dp` `colors.border`, `borderRadius: 999`.
       - Wi-Fi icon: `26 dp` (was `20 dp`).
       - Vertical divider (`1.5×26 dp` `borderStrong`) when battery is shown.
       - `_BatteryGlyph`: enlarged from `28×15 dp` to **`36×20 dp`** with `2 dp` stroke.
       - Battery text: **`23 sp` w700 tabular** (was `14 sp`).
       - Charging bolt: `20 dp` `colors.accent`.
     - **Settings pill:** `Pressable`, `height: 68 dp`, `padding: 0 24 0 20 dp` (~`168×68 dp`), `colors.surfaceStrong`, `2.0 dp` `colors.borderStrong`, subtle elevation shadow.
       - `settings.svg` `28 dp` `colors.ink` + `11 dp` gap + `'Settings'` `22 sp` w700 `colors.ink`.
       - Update dot (`Key('settings-update-dot')`): enlarged from `9×9 dp` to **`14×14 dp`** `colors.warning` with `2.5 dp` border, anchored top-right of the Settings pill.

3. **`ObdCard` & `GpsSpeedCard` (`obd_card.dart`, `gps_speed_card.dart`)**
   - Card padding: `24×26 dp`, radius `26 dp`, `1.5 dp` border.
   - Single prominent top row:
     - Left: Speed number at **`80 sp` w700 tabular** (was `46 sp`) + `12 dp` + `'km/h'` at **`24 sp` w600 `inkMuted`** (was `12 sp`).
     - Right: Source pill badge (`padding: 8×16 dp`, `colors.accentSoft`, `9 dp` live dot + `16 sp` w700 `colors.accent`: `'OBD-II · Live'` or `'GPS'`). Replaces the tiny `9–10 sp` `FROM LOCATION` / `LIVE` uppercase labels.
   - `ObdCard` throttle row (below speed): `'Throttle'` `19 sp` w600 `inkMuted` + `'38%'` `21 sp` w700 tabular; progress bar height increased from `6 dp` to **`12 dp`**.
   - `GpsSpeedCard` keeps a clean height parity (`Live speed from device location` in `18 sp` muted, or compact height when desired so the Media card gains extra height). No fuel economy or MAF metrics added (per `AGENTS.md` 1.2.10 rule).

4. **`VolumeCard` (`lib/features/home/widgets/volume_card.dart`)**
   - Card padding: `24×26 dp`, radius `26 dp`.
   - **Row 1 — Now Playing & Playback Ring:**
     - Left: `_VolumeRing` enlarged to **`104×104 dp`** (was `92 dp` / `78 dp`), `7 dp` stroke track/progress arc, **`74 dp` solid `colors.accent` inner circle** with `34 dp` `colors.accentInk` play/pause icon (far higher contrast than the old soft-tinted ring).
     - Right (replaces the buried 12 sp marquee at the very bottom!):
       - Status line: `'Now playing'` / `'Paused'` in `16 sp` w700 `colors.accent` (or `'Nothing playing'` in `22 sp` muted when idle).
       - Track title: **`25 sp` w700 `colors.ink`** (was **`12 sp`**!) using `MarqueeText` only while playing.
       - Artist: **`19 sp` w500 `colors.inkMuted`** (parsed from `media.artist` rather than crammed onto one line with `—`).
   - **Row 2 — Volume Readout & Fat Slider:**
     - Header row (retains long-press `onToggleDiagnostics`): `'Media volume'` **`19 sp` w600 `inkMuted`** + **`32 sp` w700 tabular** percentage (`64%` / `64%?` when unconfirmed).
     - Slider: `trackHeight: 12 dp` (was `6 dp`), `enabledThumbRadius: 16 dp` (was `10 dp`), `overlayRadius: 28 dp`.
   - **Row 3 — Touch Controls (`−` / `Mute` / `+`):**
     - Height increased from `40 dp` to **`60 dp`** (`52 dp` compact), rounded-rect radius `20 dp` (`68×60 dp` for `−` and `+`, `Expanded` for `Mute`/`Unmute`).
     - Icons `28 dp`, `'Mute'` / `'Unmute'` text **`21 sp` w700** (was `12 sp`).
     - Fixed-volume banner (`_fixed`): `60 dp` tall pill with `18 sp` w600 text (`'Volume is controlled by the car'`).
     - Diagnostics readout (when toggled): `14 sp` monospace-tabular box (was `10 sp`).

5. **`ShortcutGrid` & `ShortcutTile` (`shortcut_grid.dart`, `shortcut_tile.dart`)**
   - **Move title and subtitle INSIDE the tile card** instead of floating beneath it:
     - Eliminates the wasted `50 dp` external label margin per row.
     - Turns the **entire cell rectangle** (icon + label) into a single generous hit target with clear visual boundaries.
   - **Deterministic grid layouts by button count (`shortcuts.length`):**
     - `1–4` buttons: `2×2` grid (`title: 26 sp`, `subtitle: 19 sp`, icon box `84×84 dp`, icon `52 dp`).
     - `5–6` buttons: `3×2` grid (`title: 24 sp`, `subtitle: 18 sp`, icon box `76×76 dp`, icon `44 dp`) — **see Mockups 01 & 02**.
     - `7–9` buttons: `3×3` grid (`title: 22 sp`, `subtitle: 16 sp`, icon box `64×64 dp`, icon `38 dp`).
     - `10–12` buttons: `4×3` grid (`title: 20 sp`, `subtitle: 15 sp`, icon box `58×58 dp`, icon `34 dp`).
     - `13–16` buttons: `4×4` grid (`title: 19 sp`, `subtitle: 15 sp`, icon box `52×52 dp`, icon `30 dp`) — **see Mockup 03**.
   - **Active audio highlight:** When `showEqualizer == true` (exclusive Music vs. Jellyfin rule preserved), the tile gets a **`2 dp` `colors.accent` border**, `colors.accentSoft` icon well, and the animated `MusicEqualizer` anchored cleanly in the top-right corner (`18 dp` tall bars) so it never collides with text.
   - **Unassigned slot badge:** `30×30 dp` accent circle with `+` in the top-right corner (`Select app` subtitle in `colors.accent`).
   - **Bottom alignment preserved:** When a row is short (e.g., 5 tiles in a `3×2` grid), rows remain bottom-anchored (`Alignment.bottomCenter` or bottom-filled grid) per `AGENTS.md` layout convention.

---

### 4.2 Settings Screen (`lib/features/settings/`)

**Biggest architectural refactor:** Replace the single `980 dp` vertical scroll view (`settings_screen.dart`) with a **persistent two-pane landscape master-detail layout** (Mockups 04, 05, 06).

- **Top header:** `SubpageHeader(title: 'Settings', subtitle: 'CarDash $appVersion · Landscape tablet', backLabel: 'Back', showHome: true)`.
- **Left Navigation Rail (`332 dp` wide, `280 dp` compact):**
  - Six `82 dp` tall touch items inside one `SurfaceCard` (all 6 fit vertically on `1280×800` without scrolling the rail!):
    1. **General** — subtitle: `Theme, buttons, display` (`sliders-horizontal.svg`)
    2. **Media** — subtitle: `Now-playing access` (`music.svg`)
    3. **Jellyfin** — live subtitle: e.g. `Connected · DarkTower` / `Off` / `Pair again` (`headphones.svg`)
    4. **Car data** — consolidates **OBD-II**, **Speed**, and **Temperature** into one logical tab (`car.svg`) so related hardware + telemetry toggles live together without hunting through 3 separate cards
    5. **Security** — live subtitle: `PIN on` / `Cold-start PIN` (`lock.svg`)
    6. **Updates** — live subtitle: `1.2.12 available` or `Up to date` + `11 dp` yellow dot when `update.updateAvailable` (`cloud.svg`)
  - Active rail item: `colors.accentSoft` background, `2 dp` `colors.accent` border, solid `colors.accent` `46×46 dp` icon badge, `21 sp` bold title.
- **Right Detail Pane (`Expanded`, independently scrollable):**
  - **Shared control upgrades (`settings_widgets.dart`):**
    - `SettingsSwitch`: Wrap or custom-draw a **`70×40 dp`** touch switch (current default Material `Switch` is ~52×32 dp and feels cramped on a 10" car screen).
    - `SettingsActionPill` (new): Replaces all bare `TextButton`s (`Choose`, `Find`, `Allow`, `Connect`, `Remove pairing`, `Retry connection`, `Pair again`, `Set PIN`, `Check`, `Update`) with **`54–56 dp` tall pill buttons** (`padding: 0 24 dp`, `19–20 sp` bold text) in primary (`colors.accent`), secondary (`colors.surfaceStrong` + `borderStrong`), or danger (`colors.danger` outline + soft tint) variants.
    - `SettingsSegmentedControl` (new): **`50–52 dp` tall** pill segmented control used for **Theme** (`Light / Dark / Auto`), **Jellyfin Streaming quality** (`Direct / 320 kbps / 256 kbps / 192 kbps / 128 kbps` — replaces the cramped native `DropdownButton`!), **Speed source** (`OBD-II / GPS only`), and **Temperature source** (`OBD-II / GPS + Weather`).
    - `SettingsRow`: Minimum row height **`78 dp`**, `48×48 dp` icon box, `22 sp` w700 title, `17–18 sp` `inkMuted` subtitle.
  - **General pane details:**
    - Card 1: Theme segmented pill (`Light / Dark / Auto`) + Auto dark/light time pickers (shown when `Auto` selected, `76 dp` rows with `22 sp` time pills) + **Accent color** with **`52×52 dp` circles** (was `30×30 dp`) and `15 sp` color names underneath (`Green`, `Blue`, `Amber`, `Rose`, `Violet`, `Teal`).
    - Card 2: `Prevent CarDash from sleeping`, `Battery & charging`, and `Home app` (shows `Default` green badge or `56 dp` `Set as default` primary pill).
    - Card 3: `Home buttons` (`6 / 16 active` pill) with `78 dp` toggle rows for `Navigation`, `Music`, `Jellyfin`, `Radio` (tapping an app slot opens the redesigned `AppPickerSheet`).
  - **Car data pane details:**
    - Consolidates `ObdSettingsCard`, `SpeedSettingsCard`, and `TemperatureSettingsCard` into 3 clean stacked cards.
    - Replaces Android's tiny `DropdownButtonFormField` for Bluetooth device selection with a **`64 dp` tall selector row** that opens a large touch-friendly **Bluetooth Device Picker Modal** (same 2-column / 80 dp row ergonomics as `AppPickerSheet`, keeping the **Show all paired devices** toggle and **Open Bluetooth settings** pill button).
  - **Jellyfin pane details:**
    - Keeps Quick Connect as the sole auth flow; enlarges Quick Connect code card to **`48 sp` bold tabular** with `8 dp` tracking so it is readable from the driver seat while typing on a phone.
    - Replaces the `JellyfinGenreDialog` (`jellyfin_genre_dialog.dart`) small checkbox rows with **`72 dp` tall 2-column selectable genre chips/rows** (`20 sp` family label + `16 sp` count), `64 dp` search bar, and `58 dp` `Cancel` / `Save` pills.

---

### 4.3 Jellyfin Dashboard & Album Page (`lib/features/jellyfin/`)

**Jellyfin Dashboard (`jellyfin_dashboard_screen.dart` — Mockup 07):**
- **Header:** Unified `SubpageHeader(title: 'Jellyfin', subtitle: 'Music library · $serverName', backLabel: 'Back', showHome: true)`.
- **Tabs row (`54 dp` height):** Replace the thin `16 sp` underlined text tabs (`Albums`, `Favorites`, `Artists`) with **`54 dp` tall touch pills**:
  - `Albums` (`colors.accent` active fill, `21 sp` bold)
  - `Favorites` (with `heart.svg` icon, `21 sp`)
  - `Artists` (dashed border disabled pill, preserving current disabled state)
  - Right-aligned **`Shuffle random` pill** (`54 dp` tall, `refresh-cw.svg` `22 dp` + `19 sp` label) — replaces the tiny **`34×34 dp`** `_ShuffleButton` circle!
- **Album sections — eliminate vertical squashing:**
  - *Current problem:* Three `Expanded` rows forced into ~580 dp of height leave only ~185 dp per section, squeezing covers down to ~115 dp and forcing 12–14 sp truncated text.
  - *Redesign:* Wrap the three sections (`Recently played`, `Recently added`, `Random`) inside a smooth **`ListView`** so each row gets full breathing room:
    - Section headers: **`25 sp` w700**.
    - Album grid: **5 columns** at `1280×800` (4 columns at `1024×600`) with `20 dp` gaps → each square cover is **`~220×220 dp`** (almost **2× the area** of the old 150 dp covers!).
    - Album title: **`21 sp` w700** (was `14 sp`); Artist: **`17 sp` w500 `inkMuted`** (was `12 sp`).
    - Playing indicator badge on cover: enlarged from `26 dp` to **`42×42 dp`** solid `colors.accent` circle with `22 dp` icon.
  - **Favorites tab:** Same 5-column (4-column compact) scrollable grid with `21 sp` / `17 sp` labels; centered `24 sp` `'No favorites'` empty state.

**Jellyfin Album Page (`jellyfin_album_screen.dart` — Mockup 08):**
- Retains the proven stacked layout (cover + controls on top, tracks below) and `ProductionYear` header suffix (`Device (2013)`), upgraded for driving readability:
- **Header:** Unified `SubpageHeader(title: '$title', subtitle: '${album.artist} · ${tracks.length} tracks', backLabel: 'Albums', showHome: true)` — removes redundant `'Album'` eyebrow label.
- **Top Hero Row:**
  - Album cover: `244×244 dp` (`190 dp` compact), `26 dp` radius, `2 dp` `borderStrong`.
  - Track metadata: `'Now playing · Track 2 of 10'` (`17 sp` w700 `colors.accent`), track title **`34 sp` w700** (was `24 sp`), artist **`21 sp` w500** (was `14 sp`).
  - **Transport & Seek Card (`jellyfin-album-progress-card`):**
    - Seek row: elapsed time **`19 sp` w700 tabular** on the left, **`10 dp` thick slider** with **`28 dp` thumb** in the middle, total time **`19 sp` w600 tabular** on the right (replaces tiny `12 sp` `0:00 / 3:28` crammed to one side).
    - Controls row:
      - Left: Favorite heart **`72×72 dp`** (`34 dp` icon, `2 dp` accent border when favorited).
      - Center: Previous **`68×68 dp`** (`30 dp` icon), Play/Pause **`86×86 dp`** (`38 dp` icon), Next **`68×68 dp`** (`30 dp` icon) with `22 dp` spacing.
      - Right: Volume `−`, `Mute/Unmute`, `+` each **`66×66 dp`** (`28 dp` icons, `10 dp` gap).
- **Track List (`_TrackRow`):**
  - Row height increased to **`64 dp`** (was ~44 dp with `12 dp` padding).
  - Track index: `19 sp` w700 tabular; Track name: **`22 sp`** (`w700` active / `w500` normal, was `14 sp`); Duration: **`20 sp` w600 tabular** (was `12 sp`); Active playing icon: `24 dp` (was `14 dp`).
  - Active track row uses `colors.accentSoft` fill + `1.5 dp` `colors.accent` border with `16 dp` radius.

---

### 4.4 All Apps Screen & Modals (`lib/features/apps/`, `pinned_app_actions.dart`)

**All Apps (`all_apps_screen.dart` — Mockup 09):**
- **Header:** `SubpageHeader` with `CarDashBackButton('Back')`, `38 sp` `'All apps'`, `18 sp` `'18 installed · Hold to pin'`, **`310×68 dp` pill search input** (`20 sp` text, `24 dp` search icon, clear button when non-empty), and `SubpageStatusStrip(showHome: false)` (Back already returns to Home).
- **App Grid:** Change from cramped `maxCrossAxisExtent: 162, mainAxisExtent: 150` (7 small tiles per row with 12 sp labels) to **5 columns** (`maxCrossAxisExtent: 250, mainAxisExtent: 196`, `18 dp` spacing; 4 columns on `1024×600`):
  - App icon: **`68×68 dp`** (was `46 dp`).
  - App label: **`19 sp` w700** (was `12 sp` `bodySmall`!).
  - New **`Pinned` badge** (`14 sp` w700 accent pill in top-right) so the driver can immediately see which apps are already on Home.

**App Picker Sheet (`app_picker_sheet.dart` — Mockup 11):**
- Replace narrow phone-style bottom sheet (`ListView` of tiny `42 dp` rows + `40 dp` `X` close circle) with a **centered landscape tablet modal (`980×690 dp`, 88% viewport max)**:
  - Header: `32 sp` title, `18 sp` current assignment, **`60 dp` tall `Clear slot` danger pill**, and **`60 dp` tall `✕ Close` labeled pill** (replaces tiny `40 dp` circle).
  - Search bar: `64 dp` tall, `21 sp` text, `26 dp` icon.
  - App list: **2-column `GridView`** of **`86 dp` tall cards** with `52×52 dp` icons, `21 sp` bold app names, `15 sp` status subtitle, and `36×36 dp` check badge.

**Pinned App Menu & Icon Picker (`pinned_app_actions.dart`):**
- Long-press menu card: widen from `480 dp` to `560 dp`; enlarge close button from `38 dp` to **`56 dp` labeled `Close` pill**; enlarge `Rename`, `Change icon`, and `Remove` action rows to **`76 dp` tall** with `22 sp` w700 text and `28 dp` icons.
- Icon picker sheet: centered `980×690 dp` landscape modal; icon cells enlarged from `116×108 dp` to **`152×132 dp`** with `44 dp` stylized SVG icons and `17 sp` labels.

---

### 4.5 Lock Screen, PIN Setup & Night Mode (`lib/features/lock/`, `night_mode_overlay.dart`)

**Lock Screen (`lock_screen.dart`, `pin_pad.dart` — Mockup 10):**
- *Current problem:* A portrait-oriented vertical stack centered in a `420 dp` column wastes 65% of the 10-inch landscape screen and keeps keypad keys at `76×68 dp` with `26 sp` numbers.
- *Redesign:* **Two-column landscape split** (`gap: 84 dp`):
  - Left column (`440 dp`): `BrandMark` (`12 dp` dots) + `'CarDash'` (`28 sp`), live **84 sp clock** + **24 sp date**, divider, `'Enter PIN'` (`36 sp`), `'Requested once on cold start.'` (`20 sp`), and enlarged **`26×26 dp` `PinDots`** (`22 dp` spacing, was `16 dp`).
  - Right column (`460 dp`): Oversized 3×4 `PinKeypad` with **`140×92 dp` keys** (`26 dp` radius, `2 dp` `borderStrong`), **`38 sp` w700 tabular digits**, and `34 dp` backspace icon.
- **`PinSetupScreen` (`pin_setup_screen.dart`):** Uses unified `CarDashBackButton` + step pill (`1 of 2` at `20 sp`) and the same two-column landscape layout with the enlarged `PinKeypad`.
- **`NightModeOverlay` (`night_mode_overlay.dart`):** Increase clock from `84 sp` w300 (12% opacity) to **`112 sp` w400** (16% white opacity) so it remains effortless to read at a glance in pitch darkness without creating cabin glare.

---

## 5. Responsive Behavior (`1280×800`, `1280×720`, `1024×600`)

Define a single `CarDashLayoutScale` helper (`lib/core/theme/layout_scale.dart`) driven by `MediaQuery.sizeOf(context)`:

| Tier | Condition | Horizontal padding | Back pill | Top strip height | Left Home column | Type scale factor | Jellyfin / All Apps cols |
|---|---|---|---|---|---|---|---|
| **Standard 10" (`1280×800`)** | `w >= 1120 && h >= 740` | `34 dp` (Home) / `32 dp` (subpages) | `152×76 dp` | `68 dp` | `472 dp` (`444 dp` dense) | `1.00×` | 5 cols |
| **Wide 16:9 (`1280×720`)** | `w >= 1120 && h < 740` | `30 dp` | `144×68 dp` | `62 dp` | `456 dp` (`432 dp` dense) | `0.94×` | 5 cols |
| **Compact 7"–8" (`1024×600`)** | `w < 1120 || h < 660` | `20 dp` | `128×60 dp` | `54 dp` | `376 dp` (`352 dp` dense) | `0.82×` | 4 cols |

Every widget test in `test/` should assert zero overflow (`tester.takeException() == null`) across all three viewport sizes (`1280×800`, `1280×720`, `1024×600`) for both 6-button and 16-button Home configurations.

---

## 6. File-by-File Implementation Roadmap

When approved, implementation should proceed in four clean, testable vertical slices (no behavior or native-bridge changes — pure UI/widget refactor):

### Phase 1 — Design Tokens & Shared Navigation Chrome
- **Modify:** `lib/core/theme/app_colors.dart` — lift `inkMuted`/`inkFaint`/`border`, add `borderStrong`, update `darkFor`/`lightFor`/`lerp`/`copyWith`.
- **Modify:** `lib/core/theme/app_theme.dart` — apply new driving-legible `TextTheme`, thicker `SliderTheme` (`trackHeight: 12`, `thumbRadius: 16`), larger `InputDecorationTheme` (`64 dp` height, `20 sp` text).
- **Modify:** `lib/core/widgets/surface_card.dart` — `1.5 dp` border stroke default, radius `26 dp`.
- **Create:** `lib/core/theme/layout_scale.dart` — centralized `standard` / `wide720` / `compact600` metrics.
- **Create:** `lib/core/widgets/cardash_back_button.dart` — unified `152×76 dp` labeled Back pill.
- **Create:** `lib/core/widgets/subpage_status_strip.dart` — unified framed `68 dp` telemetry pill + `68 dp` Home pill.
- **Create:** `lib/core/widgets/subpage_header.dart` — standard subpage header bar.
- **Delete:** `lib/features/jellyfin/widgets/jellyfin_back_button.dart`, `lib/features/jellyfin/widgets/jellyfin_status_strip.dart` (migrating all usages and test keys cleanly to the shared widgets).

### Phase 2 — Home Screen Cockpit Refactor
- **Modify:** `lib/features/home/home_screen.dart` — new `102 dp` top bar, full-height left instrument column (drop bottom label-allowance inset), aligned right shortcut grid.
- **Modify:** `lib/features/home/widgets/clock_block.dart` — `88 sp` clock + horizontal date & temperature pill badge (with red ice-warning styling `< 3°C`).
- **Modify:** `lib/features/home/widgets/status_cluster.dart` — separate passive `68 dp` status pill (26 dp Wi-Fi, 36×20 dp battery, 23 sp text) from dedicated `168×68 dp` `Settings` pill with `14 dp` update dot.
- **Modify:** `lib/features/home/widgets/obd_card.dart` & `gps_speed_card.dart` — `80 sp` speed readout, pill source badge, `12 dp` throttle bar.
- **Modify:** `lib/features/home/widgets/volume_card.dart` — `104 dp` play/pause ring with filled center, `25 sp` track title + `19 sp` artist beside ring, `32 sp` volume %, `12 dp` slider, `60 dp` `− / Mute / +` touch buttons.
- **Modify:** `lib/features/home/widgets/shortcut_grid.dart` & `shortcut_tile.dart` — deterministic `2×2` / `3×2` / `3×3` / `4×3` / `4×4` grid, internal labels (`19–26 sp`), accent border + top-right equalizer when playing.
- **Modify:** `lib/features/home/widgets/night_mode_overlay.dart` — `112 sp` dim clock.

### Phase 3 — Two-Pane Settings & Touch Controls
- **Modify:** `lib/features/settings/settings_widgets.dart` — add `70×40 dp` `SettingsSwitch`, `SettingsActionPill`, `SettingsSegmentedControl`, `SettingsRow`, `SettingsSelectorRow`.
- **Modify:** `lib/features/settings/settings_screen.dart` — convert to persistent `332 dp` left category rail + right scrollable detail pane using `SubpageHeader`; enlarge accent swatches to `52 dp` with labels.
- **Modify:** `lib/features/settings/jellyfin_settings_card.dart` — replace `DropdownButton` with 5-option `SettingsSegmentedControl`, enlarge Quick Connect code to `48 sp`, upgrade action links to `56 dp` pills.
- **Modify:** `lib/features/settings/obd_settings_card.dart`, `speed_settings_card.dart`, `temperature_settings_card.dart` — consolidate under `Car data` tab; replace `DropdownButtonFormField` with touch-friendly Bluetooth picker modal; use segmented controls for Speed and Temperature sources.
- **Modify:** `lib/features/settings/jellyfin_genre_dialog.dart` — 2-column `72 dp` genre selection grid + `64 dp` search + `58 dp` pills.

### Phase 4 — Jellyfin, All Apps, Modals & PIN Lock
- **Modify:** `lib/features/jellyfin/jellyfin_dashboard_screen.dart` — `SubpageHeader`, `54 dp` pill tabs + `Shuffle random` pill, scrollable 5-column (4-column compact) album sections with ~`220 dp` covers and `21/17 sp` labels.
- **Modify:** `lib/features/jellyfin/jellyfin_album_screen.dart` — `SubpageHeader(backLabel: 'Albums')`, `34 sp` track title, split `19 sp` elapsed/total timers around `10 dp` seek bar, `72/68/86/66 dp` buttons, `64 dp` track rows with `22 sp` titles.
- **Modify:** `lib/features/apps/all_apps_screen.dart` — `SubpageHeader` + `68 dp` search pill, 5-column grid with `68 dp` icons, `19 sp` names, and `Pinned` badges.
- **Modify:** `lib/features/apps/app_picker_sheet.dart` & `lib/features/home/pinned_app_actions.dart` — wide `980×690 dp` landscape tablet modals with 2-column `86 dp` touch rows and `60 dp` labeled Close/Clear pills.
- **Modify:** `lib/features/lock/lock_screen.dart`, `pin_setup_screen.dart`, `pin_pad.dart` — landscape two-column split with live `84 sp` clock, `26 dp` dots, and `140×92 dp` `38 sp` keypad buttons.
- **Update tests & docs:** Update widget tests in `test/` for new widget keys/structure, add viewport matrix tests (`1280×800`, `1280×720`, `1024×600`), recapture `docs/screenshots/`, and update `README.md`, `AGENTS.md`, and `docs/IMPLEMENTATION_PLAN.md` in the implementation PR.

---

## 7. Invariants Preserved (No Regressions)

- **Zero native/permission changes:** All Kotlin bridges (`LauncherBridge`, `SystemBridge`, `SyuVolumeBridge`, `TelemetryBridge`, `ObdService`, `MediaBridge`, `JellyfinPlaybackService`) stay untouched.
- **Zero business-logic changes:** All `ChangeNotifier` controllers, `SettingsRepository` keys, Jellyfin Quick Connect flow, Media3 playback reporting, exclusive Music/Jellyfin equalizer guard, 1.6 s volume settle window, cold-start-only PIN rule, and OBD background persistence remain intact.
- **All existing `Key` hooks respected or migrated cleanly:** `Key('settings-update-dot')`, `ValueKey('jellyfin-status-strip')` (or unified strip key), `ValueKey('jellyfin-album-cover')`, `ValueKey('jellyfin-album-progress-card')`, `ValueKey('jellyfin-album-track-list')`.

---

## 8. Approval Checklist

Before handing this plan to implementation, please confirm:

1. **Overall aesthetic & scale:** Are the font sizes (`88 sp` clock, `80 sp` speed, `24–25 sp` titles, `18–20 sp` secondary text) and contrast levels right for your 10-inch dashboard tablet?
2. **Settings two-pane grouping:** Is merging **OBD-II**, **Speed**, and **Temperature** under one **Car data** rail item (leaving 6 rail tabs total: General, Media, Jellyfin, Car data, Security, Updates) preferred over 8 separate rail items?
3. **Jellyfin Dashboard scrolling:** Confirm switching from 3 vertically compressed rows to scrollable full-size 5-column rows (~220 dp covers, 21 sp album titles) so album names and covers are readable at a glance.
4. **Home shortcut tiles:** Confirm placing tile labels *inside* the rounded tile cards (making the entire cell clickable and much taller) and showing `4×4` for 13–16 pinned apps.
