# CarDash — 10-Inch Automotive UI Redesign Plan

> **Status:** Proposal for approval on branch `ui-redesign-plan` (no application source code modified).  
> **Target hardware:** 10.1-inch landscape car dashboard tablet (`1280×800`, physical display `~217 × 136 mm`, `~5.9 dp/mm`), with responsive fallback for `1280×720` and `1024×600`.  
> **Design standard:** True automotive / Android Automotive OS scale — **every primary button ≥ `80–92 dp` (~14–16 mm)**, **every driving text readout ≥ `24–34 sp`**, **hero gauges `102–124 sp` (~17–21 mm tall)**, zero paragraph filler, zero 10–16 sp micro-text.

---

## 1. Why the Current UI Fails While Driving (Exact Code Audit)

On a 10.1-inch `1280×800` tablet mounted at ~70 cm arm's length, `1 dp ≈ 0.17 mm` (`6 dp ≈ 1 mm`). Anything under `20 sp` is **< 3.4 mm tall** (smaller than car climate-control print), and anything under `60 dp` is **< 10 mm wide** (smaller than a fingertip on a bumpy road).

| Driver-reported issue | Current code | Physical size on 10" tablet | Redesigned spec (physical size on 10") |
|---|---|---|---|
| **Back button barely pressable** | Duplicate bare circles (`settings_screen.dart:61`, `all_apps_screen.dart:244`, `pin_setup_screen.dart:231`, `jellyfin_back_button.dart:17`), flat `surface` fill, `1 dp` faint border, no text | Low-contrast faint circle blending into background | Unified `CarDashBackButton`: **`192×92 dp` (`32×15.6 mm`) labeled pill** (`← Back`), `2.5 dp` `borderBtn` stroke, elevated fill + subtle top bevel, `40 dp` arrow + **`32 sp` bold label** |
| **Settings button hard to press** | `status_cluster.dart:64` — **`30×30 dp`** gear circle trapped inside the Wi-Fi/battery pill | **`5.1 × 5.1 mm`** (`900 dp²`) — smaller than a pencil eraser | Standalone **`218×92 dp` (`37×15.6 mm`) labeled `⚙ Settings` pill** with `36 dp` icon, **`30 sp` bold text**, `18 dp` yellow update dot (**22× larger hit area**) |
| **Top-right corner bar barely visible** | `status_cluster.dart:33` (`13–14 sp` text); `jellyfin_status_strip.dart:91` (unframed `14–16 sp` text + **`42×42 dp`** Home circle) | `2.4 mm` tall borderless text + `7 mm` Home dot | Framed **`92 dp` (`15.6 mm`) tall telemetry pill** with **`38 sp` time**, **`36 sp` accent speed**, **`34 sp` temperature** + separate **`92 dp` tall labeled `Home` pill** (`36 dp` icon + `30 sp` text) |
| **Settings screen is tiny** | Single narrow vertical scroll (`settings_screen.dart:54`), `12–16 sp` copy, default Material `Switch`, `30 dp` accent dots, bare `TextButton`s, tiny native dropdowns | `2.0–2.7 mm` text; endless scrolling | **Two-pane automotive split**: `326 dp` left rail of **6 massive `98 dp` tall category buttons (`28 sp` bold)** + right detail pane with **`29–32 sp` titles**, **`20–23 sp` status**, **`92×52 dp` switches**, **`68 dp` accent circles**, **`68–70 dp` pill CTAs**, **`64 dp` segmented pills** |
| **Main screen information is tiny & compressed** | `clock_block.dart` (`72 sp` clock, `16 sp` date, **`14 sp` temp**); `obd_card.dart`/`gps_speed_card.dart` (`46 sp` speed, `10–12 sp` labels); `volume_card.dart` (**`12 sp` song title**, `40 dp` −/Mute/+ buttons); `shortcut_tile.dart` (`10–16 sp` floating labels) | **`2.0 mm` song title**, `2.4 mm` temperature, `6.8 mm` volume buttons, huge wasted void on left | **True Cockpit Scale**: **`102 sp` clock**, **`28 sp` date & temp pill**, **`124 sp` (`21 mm`) speed**, **`124 dp` play/pause ring**, **`34 sp` song title + `26 sp` artist**, **`44 sp` volume %**, **`20 dp` thick slider**, **`82 dp` (`14 mm`) tall `− / Mute / +` buttons**, full-height shortcut tiles with **`32 sp` bold titles** (`24 sp` in 16-button `4×4` mode) |

---

## 2. Visual Mockup Gallery (1280×800 Native Resolution)

Every mockup below is rendered 1:1 at `1280×800` using CarDash's bundled **Manrope** typeface and Lucide icon set.

### True-Scale Ergonomic Comparison (Before vs. After)

![Before vs After True 10-Inch Scale](docs/redesign/mockups/12-ergonomics-before-after.png)

### Home Screen — Dark, Light & 16-Button Maximum Density

| Dark Theme (Cockpit + OBD-II + Active Jellyfin) | Light Theme (High-Glare Daylight) |
|---|---|
| ![Home Dark](docs/redesign/mockups/01-home-dark.png) | ![Home Light](docs/redesign/mockups/02-home-light.png) |

**16-Button Max Density (`4×4`, Blue Accent, GPS Speed, Sub-3°C Ice Alert):**

![Home 16-Button Dense](docs/redesign/mockups/03-home-16-dense.png)

### Settings — Two-Pane Automotive Split

| General (Dark) | Jellyfin (Light) |
|---|---|
| ![Settings General](docs/redesign/mockups/04-settings-general.png) | ![Settings Jellyfin Light](docs/redesign/mockups/05-settings-jellyfin-light.png) |

**Car Data (OBD-II + Speed + Temperature Consolidated):**

![Settings Car Data](docs/redesign/mockups/06-settings-car-data.png)

### Jellyfin — 4-Column Dashboard & Album Player

| Jellyfin Dashboard (4-Column Full-Size Covers) | Jellyfin Album Player |
|---|---|
| ![Jellyfin Dashboard](docs/redesign/mockups/07-jellyfin-dashboard.png) | ![Jellyfin Album](docs/redesign/mockups/08-jellyfin-album.png) |

### All Apps, App Picker Modal & Cold-Start PIN Lock

| All Apps (`4×3` Giant Cards) | App Picker Modal (Near-Fullscreen 2-Column) |
|---|---|
| ![All Apps](docs/redesign/mockups/09-all-apps.png) | ![App Picker Modal](docs/redesign/mockups/11-app-picker-modal.png) |

**Cold-Start PIN Lock (`126 dp` Tall Keys, `54 sp` Digits):**

![PIN Lock](docs/redesign/mockups/10-pin-lock.png)

---

## 3. Automotive Design System Specification

### 3.1 Hard Ergonomic Floors (at `1280×800`)

1. **Primary navigation & transport buttons:** `80–102 dp` tall (`13.6–17.3 mm`).
2. **Secondary interactive controls (switches, segmented pills, modal actions):** `52–76 dp` tall (`9–13 mm`).
3. **Driving-screen text floor (Home, Jellyfin, All apps):** **`22 sp` minimum** for secondary metadata (`24–34 sp` for primary labels, `102–124 sp` for hero clock/speed). Zero `10–18 sp` text on any driving surface.
4. **Settings text floor:** **`20–23 sp`** for subtitles/values, **`28–32 sp`** for all labels and category items. Eliminate multi-sentence explanation paragraphs from cards.
5. **Visual figure-ground separation:** Every tappable button uses `surfaceBtn` + `2.5 dp` `borderBtn` + subtle top highlight rim so touchable controls pop unmistakably from passive `surface` panels.
6. **Zero blur / zero continuous decorative animation:** Keeps frame times flat on Android 10 head units and satisfies `AGENTS.md`.

### 3.2 High-Contrast Color Tokens (`lib/core/theme/app_colors.dart`)

Pure white primary ink in dark mode and deep charcoal in light mode maximize readability under windshield glare and night driving while keeping all 6 `AccentChoice` palettes (`Green`, `Blue`, `Amber`, `Rose`, `Violet`, `Teal`).

| Token | Current Dark | New Dark | Current Light | New Light | Role |
|---|---|---|---|---|---|
| `canvas` | `#0B0F0C` | **`#070908`** | `#F2F1EC` | **`#E8E7DF`** | Base background |
| `canvasDeep` | `#070A08` | **`#040504`** | `#E8E8E0` | **`#DFDDD3`** | Gradient end |
| `surface` | `#151A15` | **`#131815`** | `#FBFBF8` | **`#F7F6F1`** | Passive panels (`2 dp` `border`) |
| `surfaceStrong` (`surfaceBtn`) | `#1B211A` | **`#1E2521`** | `#FFFFFF` | **`#FFFFFF`** | Interactive buttons & tiles (`2.5 dp` `borderBtn`) |
| `ink` | `#F1F3EC` | **`#FFFFFF`** | `#131711` | **`#0C100B`** | Primary text (`>16:1` contrast) |
| `inkMuted` | `#9AA294` | **`#C8D2C5`** | `#646A60` | **`#3A4238`** | Secondary text (`>9:1` contrast) |
| `inkFaint` | `#6F776C` | **`#8D988A`** | `#8B9188` | **`#636C60`** | Disabled/placeholder only |
| `border` | `#293026` | **`#2A332D`** | `#DDDCD4` | **`#C5C5B9`** | Passive panel stroke (`2.0 dp`) |
| **`borderStrong` (new)** | — | **`#445248`** | — | **`#9EA093`** | Button / interactive pill stroke (`2.5 dp`) |
| `danger` | `#E08A76` | **`#FF7B6B`** | `#A74736` | **`#B32B1D`** | Ice alert (`<3°C`), destructive pills |
| `warning` | `#FFC928` | **`#FFD43B`** | `#D89B00` | **`#C98A00`** | Update dot (`18 dp`) |

### 3.3 Automotive Typography Scale (`lib/core/theme/app_theme.dart`)

Uses bundled **Manrope** with **ExtraBold (`w800`)** on headlines/numbers/buttons and **SemiBold/Bold (`w600–w700`)** on secondary text, plus `FontFeature.tabularFigures()` on every numeric metric.

| Role | Current | New (`1280×800`) | Compact (`1024×600`) | Usage |
|---|---|---|---|---|
| `displayLarge` | 68 sp / w600 | **`124 sp / w800`** (`-4.5` tracking) | 96 sp | Home speed km/h readout |
| `displayMedium` | 52 sp / w600 | **`102 sp / w800`** (`-4.0` tracking) | 80 sp | Home & PIN hero clock (`118 sp` on PIN) |
| `displaySmall` | 42 sp / w600 | **`54 sp / w800`** | 44 sp | PIN keypad digits, Quick Connect code |
| `headlineLarge` | 34 sp / w600 | **`46–48 sp / w800`** (`-1.2` tracking) | 36 sp | Subpage headers (Settings, Jellyfin, Apps) |
| `headlineMedium` | 28 sp / w600 | **`44 sp / w800`** | 34 sp | Home Volume %, Album now-playing title |
| `headlineSmall` | 24 sp / w600 | **`36–38 sp / w800`** | 28 sp | Top-right bar time/speed, modal titles |
| `titleLarge` | 20 sp / w600 | **`32–34 sp / w800`** | 25 sp | Home song title, shortcut tile titles, Back pill, temp/battery |
| `titleMedium` | 16 sp / w600 | **`28–30 sp / w800`** | 22 sp | Settings row titles, nav rail labels, track names, primary CTAs |
| `titleSmall` | 14 sp / w600 | **`26–27 sp / w800`** | 20 sp | Album card titles, All Apps labels, Mute button, pill tabs |
| `bodyLarge` | 16 sp / w400 | **`24–26 sp / w700`** | 19 sp | Artist names, dense 16-tile labels, seek timers, Throttle label |
| `bodyMedium` | 14 sp / w400 | **`21–23 sp / w600`** | 17 sp | Tile subtitles, album artists, settings secondary values |
| `bodySmall` | 12 sp / w400 | **`20 sp / w600`** | 16 sp | Absolute text floor (short settings helper line) |

### 3.4 Unified Shared Chrome (`lib/core/widgets/`)

Replace all four duplicate back buttons and the borderless `JellyfinStatusStrip` with three shared widgets used consistently across **Settings**, **Jellyfin Dashboard**, **Jellyfin Album**, **All Apps**, and **PIN Setup**:

1. **`CarDashBackButton`** (`lib/core/widgets/cardash_back_button.dart`)
   - **`192×92 dp` (`32×15.6 mm`)** pill (`156×74 dp` compact), `surfaceBtn`, `2.5 dp` `borderStrong`, top highlight rim, `arrow-left.svg` (`40 dp`, `2.6` stroke) + `'Back'` (`32 sp` w800).
2. **`SubpageStatusStrip`** (`lib/core/widgets/subpage_status_strip.dart`)
   - Telemetry pill: **`92 dp` tall**, `26 dp` horizontal padding, `colors.surface` + `2 dp` `borderStrong`:
     - Clock: **`38 sp` w800 tabular**
     - Vertical divider (`2×36 dp`)
     - Speed: **`36 sp` w800 `colors.accent`** + `21 sp` `km/h` (shown when `speedEnabled`)
     - Vertical divider (`2×36 dp`)
     - Temperature: `28 dp` thermometer + **`34 sp` w800** (`colors.danger` when `< 3°C`, shown when `temperatureEnabled`)
   - Separate **`Home` pill** (`showHome: true`): **`92 dp` tall**, `surfaceBtn`, `2.5 dp` `borderStrong`, `home.svg` (`36 dp`) + `'Home'` (`30 sp` w800). Pops to Home route.
3. **`SubpageHeader`** (`lib/core/widgets/subpage_header.dart`)
   - Fixed `94 dp` bar: `[CarDashBackButton] + 18–20 dp + [42–48 sp Title] + [optional Search pill] + [SubpageStatusStrip]`.

---

## 4. Detailed Element-by-Element Refactoring Plan

### 4.1 Home Screen (`lib/features/home/`)

**Screen grid (`home_screen.dart`):**
- Tight automotive outer margins: `EdgeInsets.fromLTRB(22, 18, 22, 20)` (`14, 12, 14, 14` compact) so the entire 10-inch glass is spent on large instruments and buttons, not empty padding.
- **Top Bar (`102 dp` height):**
  - Left: `ClockBlock` (`102 sp` clock + side-by-side `28 sp` short date `Tue, 15 Dec` + `28 sp` framed temperature pill `🌡 18°C`; turns red with `danger` border & soft red fill `< 3°C`).
  - Right: Passive **`92 dp` tall status pill** (`34 dp` Wi-Fi + divider + `44×25 dp` battery glyph + **`32 sp` bold battery %** + `26 dp` charging bolt) + `14 dp` gap + standalone **`218×92 dp` `⚙ Settings` pill** (`36 dp` gear + **`30 sp` bold `'Settings'`** + `18 dp` yellow update dot `Key('settings-update-dot')`).
- **Body (`Expanded`, `20 dp` gap):**
  - **Left Instrument Column (`536 dp` wide; `506 dp` in 16-button dense mode):**
    - Top: `ObdCard` / `GpsSpeedCard` (`flex: 0`):
      - **`124 sp` w800 tabular speed** + `34 sp` `'km/h'` + right-aligned `22 sp` pill badge (`• OBD-II` or `• GPS`).
      - `ObdCard` throttle row: `'Throttle'` (`24 sp`) + `'38%'` (`28 sp`) + **`18 dp` tall** rounded progress bar.
      - No MAF or fuel economy metrics (respects `AGENTS.md` 1.2.10 rule).
    - Bottom (`Expanded`): `VolumeCard`:
      - Row 1: **`124×124 dp`** progress ring (`9 dp` stroke, **`90 dp` solid accent inner circle** with `44 dp` play/pause glyph) + right column with **`34 sp` w800 song title** (`MarqueeText` while playing) + **`26 sp` w600 artist** (replaces old `12 sp` bottom caption!).
      - Row 2: `'Volume'` (`24 sp`) + **`44 sp` w800 tabular `%`** (retains long-press `onToggleDiagnostics`) + **`20 dp` thick slider track** with **`44 dp` thumb**.
      - Row 3: **`82 dp` tall** touch controls (`96×82 dp` `−` and `+` with `38 dp` strokes, `Expanded × 82 dp` `Mute`/`Unmute` with `32 dp` icon + **`28 sp` w800 label**). Fixed-volume fallback: `82 dp` pill with `24 sp` text.
  - **Right Shortcut Grid (`Expanded`, bottom-aligned when last row is partial):**
    - Labels move **inside** each elevated `btn-surface` card (`2.5 dp` border, `28 dp` radius) so the entire cell is one unmistakable target.
    - Deterministic grid rules by button count:
      - `1–4` buttons: **`2×2`** (`120 dp` icon box, `64 dp` icon, `36 sp` title, `24 sp` subtitle).
      - `5–6` buttons: **`3×2`** (`104 dp` icon box, `56 dp` icon, **`32 sp` title**, **`22 sp` subtitle**) — *Mockups 01 & 02*.
      - `7–9` buttons: **`3×3`** (`80 dp` icon box, `46 dp` icon, `28 sp` title, `20 sp` subtitle).
      - `10–12` buttons: **`4×3`** (`72 dp` icon box, `42 dp` icon, `26 sp` title, subtitle hidden to keep text huge).
      - `13–16` buttons: **`4×4`** (`66 dp` icon box, `38 dp` icon, **`24 sp` bold title**, subtitle hidden) — *Mockup 03*.
    - Active playback state (exclusive Music vs. Jellyfin rule preserved): `colors.accentSoft` tile fill, `3 dp` `colors.accent` border, solid `colors.accent` icon box, `24 dp` animated `MusicEqualizer` in top-right corner.

---

### 4.2 Settings Screen (`lib/features/settings/`)

Replaces the cramped single-column scroll with a **two-pane automotive split** (`SubpageHeader` + `326 dp` left rail + scrollable right detail pane — *Mockups 04, 05, 06*).

- **Left Navigation Rail (`326 dp` wide):**
  - 6 equal-height (`~98 dp` tall) full-width buttons inside one panel — **no scrolling required on the rail**, zero micro-subtitles:
    1. `General` (`sliders-horizontal.svg`)
    2. `Media` (`music.svg`)
    3. `Jellyfin` (`headphones.svg`)
    4. `Car data` — combines OBD-II, Speed, and Temperature (`car.svg`)
    5. `Security` (`lock.svg`)
    6. `Updates` — includes `15 dp` yellow dot when an update is ready (`cloud.svg`)
  - Each item: `56×56 dp` icon box (`30 dp` icon) + **`28 sp` w800 label**. Active item: `colors.accentSoft` fill + `2.5 dp` `colors.accent` border + solid accent icon box.
- **Shared Oversized Settings Controls (`settings_widgets.dart`):**
  - `SettingsSwitch`: **`92×52 dp`** custom automotive toggle (`38 dp` knob).
  - `SettingsPillButton`: **`68–70 dp` tall** pill (`24–25 sp` w800 text) in primary (`accent`), secondary (`surfaceBtn`), or danger (`dangerSoft` + `2 dp` `danger`) styles — replaces every bare `TextButton`.
  - `SettingsSegmentedControl`: **`58–64 dp` tall** segmented pill (`23–25 sp` bold text) — replaces small theme toggles and all native `DropdownButton`s.
  - Rows: minimum height **`92 dp`**, **`29–30 sp` w800 titles**, short **`20–22 sp`** secondary values (cut redundant multi-sentence disclaimers).
- **Per-Tab Details:**
  - **General:** Theme (`Light / Dark / Auto` `64 dp` segmented pill; `Auto` time pickers below when selected), **Accent** (`68×68 dp` circles with `32 dp` checkmark), `Keep screen awake` (`92×52 dp` switch), `Show battery status` (`92×52 dp` switch), `Home buttons` (`Configure >` opens dedicated sub-view or expands large `92 dp` slot toggle rows), and `Home app` status/button right below on scroll.
  - **Jellyfin:** Connection status + `92×52 dp` enable toggle + server URL + `68 dp` `Unpair` danger pill; `Random genres` (`70 dp` `Choose` pill → 2-column `88 dp` genre grid modal); **Audio quality** (`Direct / 320k / 256k / 192k / 128k` in a `64 dp` 5-way segmented pill); `Playback notifications` (`58 dp` `Allowed` badge or `68 dp` `Allow` pill); Quick Connect code rendered at **`56 sp` bold tabular** when pairing.
  - **Car data:** `OBD-II adapter` card with `68 dp` `Change` pill opening a full-size 2-column Bluetooth picker modal (`Show all paired devices` toggle + `Open Bluetooth settings` pill preserved); `Show speed on Home` + `OBD-II / GPS` segmented pill; `Show temperature` (`Ice warning turns red below 3°C`) + `OBD-II / Weather` segmented pill.
  - **Media / Security / Updates:** Same `92 dp` rows, `29–32 sp` titles, `70 dp` primary action pills (`Grant access`, `Set PIN` / `Change PIN` / `Remove PIN`, `Check now` / `Install update`).

---

### 4.3 Jellyfin Dashboard & Album Player (`lib/features/jellyfin/`)

**Dashboard (`jellyfin_dashboard_screen.dart` — *Mockup 07*):**
- **Header:** `SubpageHeader(title: 'Jellyfin', backLabel: 'Back', showHome: true)` (`94 dp` tall).
- **Tab Bar (`70 dp` height):**
  - `Albums` (`70 dp` accent pill, `27 sp` w800)
  - `Favorites` (`70 dp` button pill, `26 dp` heart + `27 sp` w800)
  - `Artists` (`70 dp` dashed disabled pill, `25 sp`)
  - Right-aligned **`Shuffle` pill** (`70 dp` tall, `28 dp` refresh icon + `26 sp` label — replaces tiny `34 dp` icon circle).
- **Scrollable 4-Column Album Rows (`ListView`):**
  - Switches from 3 vertically crushed 6-column rows to **full-size 4-column scrollable sections** (`Recently played`, `Recently added`, `Random`; 3 columns on `1024×600`):
  - Section headers: **`30 sp` w800**.
  - Album covers: **`~288×288 dp`** (`48×48 mm` on 10" glass — **nearly 4× the area** of the old squeezed covers!).
  - Album title: **`27 sp` w800** (was `14 sp`); Artist: **`22 sp` w600** (was `12 sp`).
  - Active album badge: **`54×54 dp`** solid accent circle (`28 dp` icon) + `3.5 dp` accent frame.
  - **Favorites tab:** Same 4-column scrollable grid, `30 sp` `'No favorites'` empty state.

**Album Player (`jellyfin_album_screen.dart` — *Mockup 08*):**
- **Header:** `SubpageHeader(title: '$name ($year)', backLabel: 'Back', showHome: true)` (`42 sp` title).
- **Top Hero Row:**
  - Cover: **`266×266 dp`** (`28 dp` radius, `2.5 dp` `borderStrong`).
  - Now-playing title: **`44 sp` w800** (`Device · 2 / 10` at `26 sp` right-aligned).
  - **Transport & Seek Panel (`jellyfin-album-progress-card`):**
    - Seek row: **`26 sp` w800 elapsed time** | **`16 dp` thick slider (`40 dp` thumb)** | **`26 sp` w700 total time**.
    - Controls row: **`84×84 dp`** Favorite heart (`40 dp` icon) | **`84 / 102 / 84 dp`** Prev / Play-Pause / Next (`38 / 46 / 38 dp` icons) | **`80×80 dp`** Volume `− / Mute / +` trio (`36 dp` icons).
- **Track List:** **`76 dp` tall rows**, `26 sp` track number, **`29 sp` track title** (`w800` active / `w600` normal), `30 dp` playing icon, **`26 sp` duration**.

---

### 4.4 All Apps, Modals & PIN Lock (`lib/features/apps/`, `lib/features/lock/`)

- **All Apps (`all_apps_screen.dart` — *Mockup 09*):**
  - `SubpageHeader` with `192×92 dp` Back pill, `46 sp` `'Apps'`, **`88 dp` tall pill search input** (`28 sp` text, `32 dp` icon), and `92 dp` `SubpageStatusStrip(showHome: false)`.
  - **`4×3` grid** (`3` columns on `1024×600`): **`~296×208 dp` elevated app tiles**, **`86×86 dp` icons**, **`27 sp` w800 names**. Pinned apps show an accent border + `16 dp` top-right indicator dot (never collides with app icons).
- **App Picker Modal (`app_picker_sheet.dart` — *Mockup 11*):**
  - Near-fullscreen centered tablet overlay (`padding: 26 dp`, `34 dp` radius): `40 sp` header, **`76 dp` tall `Clear` danger pill** + **`76 dp` tall `✕ Close` pill**, **`82 dp` search bar** (`28 sp`), and **2-column `112 dp` tall touch rows** with `68 dp` icons, **`30 sp` w800 names**, and `46 dp` checkmark badge.
- **Pinned App Actions & Icon Picker (`pinned_app_actions.dart`):**
  - Long-press menu: `620 dp` modal with `72 dp` `Close` pill and **`92 dp` tall** `Rename`, `Change icon`, `Remove` buttons (`28 sp` bold, `34 dp` icons).
  - Icon picker: same near-fullscreen modal, `180×156 dp` cells with `56 dp` icons and `22 sp` labels.
- **PIN Lock & Setup (`lock_screen.dart`, `pin_setup_screen.dart`, `pin_pad.dart` — *Mockup 10*):**
  - Two-column landscape split: left column has `36 sp` CarDash brand, **`118 sp` live clock**, `32 sp` date, **`46 sp` `'Enter PIN'`**, and **`36×36 dp` PIN dots**; right column has **`188×126 dp` keypad buttons** with **`54 sp` w800 digits** and `46 dp` backspace icon.
- **Night Mode Overlay (`night_mode_overlay.dart`):**
  - Enlarge dim clock from `84 sp` to **`136 sp` w400** (18% white opacity) for effortless night-time glances without glare.

---

## 5. Responsive Breakpoints (`lib/core/theme/layout_scale.dart`)

| Tier | Viewport | Outer padding | Header / Back / Strip height | Left Home col | Type scale | Jellyfin / All Apps cols |
|---|---|---|---|---|---|---|
| **Standard 10"** | `w >= 1120 && h >= 740` (`1280×800`) | `22 dp` | `92 dp` | `536 dp` (`506` dense) | `1.00×` | 4 cols |
| **Wide 16:9** | `w >= 1120 && h < 740` (`1280×720`) | `18 dp` | `82 dp` | `508 dp` (`480` dense) | `0.91×` | 4 cols |
| **Compact 7–8"** | `w < 1120 || h < 660` (`1024×600`) | `14 dp` | `72 dp` | `404 dp` (`384` dense) | `0.78×` | 3 cols |

---

## 6. Phased Implementation Roadmap (No Behavior or Native Changes)

1. **Phase 1 — Tokens & Shared Chrome:** Update `app_colors.dart`, `app_theme.dart`, `surface_card.dart`; add `layout_scale.dart`, `cardash_back_button.dart`, `subpage_status_strip.dart`, `subpage_header.dart`; remove `jellyfin_back_button.dart` and `jellyfin_status_strip.dart`.
2. **Phase 2 — Home Cockpit:** Refactor `home_screen.dart`, `clock_block.dart`, `status_cluster.dart`, `obd_card.dart`, `gps_speed_card.dart`, `volume_card.dart`, `shortcut_grid.dart`, `shortcut_tile.dart`, `night_mode_overlay.dart`.
3. **Phase 3 — Two-Pane Settings:** Refactor `settings_widgets.dart`, `settings_screen.dart`, `jellyfin_settings_card.dart`, `obd_settings_card.dart`, `speed_settings_card.dart`, `temperature_settings_card.dart`, `jellyfin_genre_dialog.dart`.
4. **Phase 4 — Jellyfin, All Apps, Modals, PIN & Verification:** Refactor `jellyfin_dashboard_screen.dart`, `jellyfin_album_screen.dart`, `all_apps_screen.dart`, `app_picker_sheet.dart`, `pinned_app_actions.dart`, `lock_screen.dart`, `pin_setup_screen.dart`, `pin_pad.dart`; update widget tests across `1280×800`, `1280×720`, and `1024×600`; recapture `docs/screenshots/` and update `README.md`, `AGENTS.md`, and `docs/IMPLEMENTATION_PLAN.md`.

### Preserved Invariants
- Zero Kotlin/native bridge, permission, or manifest changes.
- Zero controller, repository, Quick Connect, Media3, FYT/Syu volume, OBD background, or cold-start PIN logic changes.
- All widget test keys (`settings-update-dot`, `jellyfin-album-cover`, `jellyfin-album-progress-card`, `jellyfin-album-track-list`, status strip key) preserved or cleanly migrated.
