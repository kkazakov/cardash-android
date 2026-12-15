# CarDash Horizon — Complete UI Redesign Plan

> **Implementation note (ui-redesign branch):** Jellyfin was removed entirely before implementation because it is now a separate app. Jellyfin code, Kotlin services, permissions, dependencies, settings, tests and screens are gone from CarDash; the Jellyfin notes and mockups below are retained only as the approved planning archive. Implemented screens are captured in `docs/screenshots/`.
>
> **Planning branch:** `ui-redesign-plan`.  
> **Target:** 10.1-inch landscape car tablet (`1280×800`, ~217×136 mm, ~5.9 dp/mm), responsive to `1280×720` and `1024×600`.  
> **This is a complete redesign, not a resize:** new page architecture, new navigation model, new component grammar, new visual language, and new per-screen layouts. The old floating-card grid, thin top-left back circle, embedded setting icon, and single-column scrolling Settings are all removed.

---

## 1. Design Direction — "CarDash Horizon"

**Concept:** A full-bleed automotive cockpit built from three architectural ideas:

1. **Instrument-grade Home cockpit** — a radial speed arc pod and full-width media deck on the left, paired with 2-column horizontal **pilot tiles** on the right. No empty void, no floating labels, no boxed-in mini cards.
2. **Fixed left Navigation Spine** — every subpage (Settings, Jellyfin, Apps, pickers) gets a permanent `108 dp` left rail with `92×116 dp` **Back** and **Home** tiles, plus an `84 dp` **status ribbon** (clock, speed, temperature) framed in the top-right. Back/Home/Settings are impossible to miss from the driver's seat.
3. **Task-shaped surfaces instead of a list app** — Settings becomes a 6-tile **Hub** opening dedicated large-control panels; Jellyfin becomes a split **Now Playing deck + library**, with a two-pane immersive album player; All Apps becomes a 3×4 **App Deck**; pickers become full-screen 3-column touch sheets; PIN lock becomes a split clock + keypad plinth; night mode becomes a near-black clock face.

### Visual Identity

- **Theme:** Deep Petrol dark theme (obsidian-petrol `#0A0E11`, slate panels `#12191F`, lifted buttons `#18232B` with top rim highlight) and warm porcelain light theme (`#EDECE5` canvas, `#F8F7F1` panels, `#FFFFFF` buttons). High-glare readability with pure-white ink in dark mode and near-black ink in light mode.
- **Default accent:** **Mint `#6BE8BE`** on dark (`#11795B` on light) — calm EV-instrument glow that avoids glare at night. Six selectable accent families remain: **Mint, Sky, Amber, Rose, Violet, Teal**.
- **Type:** bundled **Manrope**; ExtraBold (`w800`) for numbers, titles, and controls; SemiBold (`w600–w700`) for metadata; tabular figures on every live metric. Driving text never drops below `22 sp`; hero numbers run `84–158 sp`.
- **Shape & depth:** large radii (`24–36 dp`), `2–2.5 dp` strokes, subtle raised-button rim + shadow to separate tappable controls from passive panels. Zero blur layers, zero decorative continuous animation (only the existing playing equalizer and 110 ms press feedback).

---

## 2. Mockup Gallery (native `1280×800` renders)

### Overview & Design System Sheet

![Complete redesign overview](docs/redesign/mockups/14-redesign-overview.png)

### Home — Cockpit (Dark, Light, and 16-Button Dense)

| Dark — OBD-II arc + media deck + 6 pilot tiles | Light — high-glare daylight |
|---|---|
| ![Home cockpit dark](docs/redesign/mockups/01-home-cockpit-dark.png) | ![Home cockpit light](docs/redesign/mockups/02-home-cockpit-light.png) |

**16-button maximum density (`4×4`), GPS speed pod, sub-3°C ice warning, Sky accent:**

![Home cockpit 16 buttons](docs/redesign/mockups/03-home-cockpit-16-buttons.png)

### Settings — Hub and Detail Panels

| Settings Hub (6 giant tiles, no scroll) | General — Theme, accent, display, home |
|---|---|
| ![Settings Hub](docs/redesign/mockups/04-settings-hub.png) | ![Settings General](docs/redesign/mockups/05-settings-general.png) |

| Car data — OBD-II, Speed, Temperature | Jellyfin — Light theme detail |
|---|---|
| ![Settings Car Data](docs/redesign/mockups/06-settings-car-data.png) | ![Settings Jellyfin light](docs/redesign/mockups/07-settings-jellyfin-light.png) |

### Jellyfin — Split Browse & Immersive Album Player

| Browse — persistent Now Playing deck + 3-column library | Album — player + full-height tracklist |
|---|---|
| ![Jellyfin Browse](docs/redesign/mockups/08-jellyfin-browse.png) | ![Jellyfin Album](docs/redesign/mockups/09-jellyfin-album.png) |

### Apps, Pickers, PIN Lock, Night Screen

| All Apps — 3×4 App Deck | App Picker — full-screen 3-column overlay |
|---|---|
| ![All Apps](docs/redesign/mockups/10-all-apps.png) | ![App Picker](docs/redesign/mockups/11-app-picker.png) |

| Cold-start PIN Lock | Long-press Night Screen |
|---|---|
| ![PIN Lock](docs/redesign/mockups/12-pin-lock.png) | ![Night Screen](docs/redesign/mockups/13-night-screen.png) |

---

## 3. Navigation Model & Shared Shell

### 3.1 Screen Graph

```
Home (Cockpit)
 ├── Settings Hub ─┬── General
 │                 ├── Media
 │                 ├── Jellyfin (detail)
 │                 ├── Car data (OBD-II + Speed + Temperature)
 │                 ├── Security
 │                 └── Updates
 ├── Jellyfin Browse ── Jellyfin Album
 ├── All Apps
 ├── App Picker / Pinned App Actions  (full-screen overlay)
 └── Night Screen (long-press empty background)
PIN Lock / PIN Setup (cold start / security setup only — no spine)
```

### 3.2 Left Navigation Spine (`lib/core/widgets/navigation_spine.dart`)

Replaces all four duplicate back buttons (`settings_screen.dart`, `all_apps_screen.dart`, `pin_setup_screen.dart`, `jellyfin_back_button.dart`) and the floating `Home` circle in `jellyfin_status_strip.dart`.

- **Size:** `108 dp` wide × full content height (`772 dp` at `1280×800`), panel fill, `30 dp` radius, `2 dp` border, `8 dp` padding.
- **Back tile (top):** `92×116 dp`, raised button (`surfaceStrong`, `2.5 dp` borderStrong, top rim + shadow), `arrow-left.svg` `38 dp` + `'Back'` `20 sp` w800. On the Album page the icon/label pops back to Jellyfin Browse.
- **Center:** `3×3` accent brand dots (`8 dp` dots, `5 dp` gaps) as a quiet anchor.
- **Home tile (bottom):** same `92×116 dp` raised tile with `home.svg` `38 dp` + `'Home'` `20 sp` w800. Always pops to the first route.

### 3.3 Subpage Header & Status Ribbon (`lib/core/widgets/subpage_header.dart`, `status_ribbon.dart`)

- **Header row:** `88 dp` tall, `14 dp` below-margin. Left: screen title `46 sp` w800 (`-1.2` tracking) + optional subtitle `22 sp` w600 muted on the same baseline; optional center slot (search bar / tabs).
- **Status ribbon:** `84 dp` tall, `22 dp` horizontal padding, `26 dp` radius, `surface` fill, `2 dp` borderStrong, inline flex with `16 dp` gaps and `2×32 dp` dividers:
  - Time: `36 sp` w800 tabular
  - Speed: `34 sp` w800 accent + `18 sp` muted `km/h` (hidden when speed is off)
  - Temperature: `thermometer.svg` `25 dp` + `32 sp` w800 (turns `danger` below `3°C`)
- Framed and solid on every subpage — replaces the invisible unframed `JellyfinStatusStrip` (`14–16 sp` text) and makes the top-right corner unmistakable.

### 3.4 Shared Automotive Controls (`lib/core/widgets/controls/`)

| Component | Spec | Replaces |
|---|---|---|
| `CockpitSwitch` | `112×64 dp` pill, `48 dp` knob, `2.5 dp` border, accent fill when on | Default Material `Switch` in settings cards |
| `CockpitSegmented` | `76 dp` tall option pills (`27 sp` w800), label + optional sublabel | Dropdowns for streaming quality, speed/temp source, theme |
| `CockpitButton` | `68–84 dp` tall pill/rounded button, `24–28 sp` w800, primary / raised / danger variants | Bare `TextButton`s and small icon circles |
| `CockpitPanel` | `30 dp` radius, `surface` fill, `2 dp` border; raised lift for tappable surfaces | `SurfaceCard` variant with thin `1 dp` borders |

---

## 4. Screen-by-Screen Refactoring Specification

### 4.1 Home — Cockpit (`lib/features/home/`)

**Layout frame:** `padding: 16 18`, `14 dp` vertical gap. Top bar `92 dp`; body fills remaining `662 dp` with `16 dp` gap.

**Top Bar (`clock_bar.dart`, replacing `clock_block.dart`):**
- Clock: **`84 sp` w800** tabular, `-3.2` tracking, `0.88` line-height (`14:32`).
- Stacked beside clock (`22 dp` gap): date **`26 sp` w700** muted (`Tuesday, 15 Dec`); temperature pill (`25 sp` w800 + `23 dp` thermometer, `2 dp` border) that switches to `danger` fill/border/text below `3°C`.
- Right side: **status pill** (`84 dp` tall, `26 dp` radius, `surface` + `2 dp` border): `wifi.svg` `32 dp`, divider, `44×24 dp` battery glyph, **`30 sp` w800 percentage**, `24 dp` charging bolt.
- **Settings button** (`84 dp` tall, padding `0 28 0 24`, `26 dp` radius, `surfaceStrong` + `2.5 dp` borderBright, rim + shadow): `settings.svg` `36 dp` + `'Settings'` **`30 sp` w800**, `18 dp` warning dot anchored top-right (`Key('settings-update-dot')`). Extracted from the passive status pill — **~22× larger hit area** than the old `30×30 dp` embedded gear.

**Left Instrument Column (`500 dp` wide, fixed):**
1. **Speed Pod** (`speed_pod.dart`, replaces `obd_card.dart` + `gps_speed_card.dart`; `272 dp` tall):
   - Header row: `'Speed'` `22 sp` w800 muted; source pill (`20 sp` w800 accent, `6×16 dp` padding, accent border/fill-soft): `● OBD-II` or `● GPS`.
   - **Open-bottom arc gauge:** SVG arc radius `102 dp`, `14 dp` stroke, `240°` sweep starting at 150° (120° open bottom gap; never a full circle), background track `panel3`, accent progress arc with round caps. Center readout: **`100 sp` w800 tabular speed** + `22 sp` `km/h`, positioned inside the arc with ≥`32 dp` horizontal clearance each side (zero collision with the track or fill arc). Uses `FittedBox` shrink only for 3-digit speeds. When speed is disabled the pod is omitted and the media deck expands.
   - Bottom **gain bar** (`ObdCard` only): `'Throttle'` `22 sp` w700 muted + `13 dp` rounded accent bar + `26 sp` w800 percentage. GPS mode shows `'Live speed from device GPS'` in `22 sp` instead. No fuel/MAF estimates (1.2.10 rule).
2. **Media Deck** (`media_deck.dart`, replaces `volume_card.dart`; fills remaining ~`376 dp`):
   - Row 1: `150×150 dp` cover (radius `24`, `2 dp` borderStrong) + `'Now playing'` `20 sp` w800 accent, **track title `36 sp` w800** (`MarqueeText` when playing), **artist `26 sp` w600 muted**.
   - Row 2: transport row centered — `72 dp` previous circle, **`96 dp` solid accent play/pause** (`42 dp` `accentInk` glyph), `72 dp` next circle.
   - Row 3: volume fader — `70×72 dp` `−` and `+` raised buttons (`30 dp` strokes), center stack: `'Volume'` `21 sp` muted + **`34 sp` w800 `%`** above a **`13 dp` track / `32 dp` thumb** slider. Retains long-press on the volume label/track for `SystemController.volumeDiagnostics`, fixed-volume banner, and the 1.6 s unconfirmed settle display (`64%?`).
   - Jellyfin vs. system media resolution, play/pause, mute state and title/progress source remain unchanged.

**Right Launch Deck (`launch_grid.dart` + `launch_tile.dart`, replacing `shortcut_grid.dart` + `shortcut_tile.dart`):**
- Adaptive grid rules (all tiles use the new **horizontal pilot-tile** or vertical dense-tile layout, labels *inside* cards):
  - `1–4` buttons: `2×2` pilot tiles (`120 dp` icon chip, `62 dp` icon, `36/24 sp`).
  - `5–6` buttons: **`2×3` pilot tiles** (`16 dp` gap, each `357×211 dp`, radius `28`, `surfaceStrong`, `2.5 dp` border): `112×112 dp` icon chip (`30 dp` radius, `56 dp` icon, `surfaceLayer` fill), text block with **`34 sp` w800 title** + **`22 sp` w600 subtitle**.
  - `7–9`: `3×3` horizontal mini-pilot tiles (`68 dp` icon chip, `28 sp` title, `20 sp` subtitle).
  - `10–12`: `4×3` vertical tiles (`72 dp` chip, `26 sp` title, no subtitle).
  - `13–16`: **`4×4` vertical dense tiles** (`11 dp` gap, each ~`177×160 dp`, radius `24`, `66 dp` chip / `36 dp` icon, **`24 sp` w800 title**, no subtitle). Pinned apps show their real icon inside a colored `22 dp`-radius chip.
- **States:** active playing tile (exclusive Music/Jellyfin rule) gets `accentSoft` fill, `2.5 dp` accent border, solid accent icon chip with `accentInk` icon, and a `22 dp` three-bar equalizer anchored top-right. Unassigned fixed slot gets dashed border + `34 dp` accent `+` badge. Last partial row remains bottom-anchored.
- Long-press behavior unchanged: fixed app slot → App Picker; pinned app → Pinned App menu; empty canvas → Night Screen; Jellyfin tile → dashboard/album with no long-press. `HomeHint` 10-minute onboarding window stays.

**Night Screen (`night_mode_overlay.dart` — Mockup 13):**
- Pure `#000000` full-screen overlay. Centered dim clock **`216 sp` w400** (`20%` white), date `40 sp` (`13%`), thermometer + temp `34 sp` (`11%`); bottom hint `'Tap anywhere to dismiss'` `24 sp` (`8%`). No brightness/wakelock changes; tap anywhere dismisses; long-press only on empty Home background.

---

### 4.2 Settings — Hub & Detail Panels (`lib/features/settings/`)

**Settings Hub (`settings_hub_screen.dart`, new — Mockup 04):**
- Shell: spine (`Back` → Home) + title `'Settings'` + status ribbon. Content: **`3×2` grid** (`16 dp` gaps, each tile `366×327 dp`, no scrolling needed).
- Each hub tile (`CockpitHubTile`): `30 dp` radius raised panel, padding `24 26`; `92×92 dp` icon chip (radius `26`, `48 dp` accent icon), `58 dp` circular `chevron-right`; title **`36 sp` w800**; live subtitle **`22 sp` w600 muted** with optional `12 dp` status dot; optional amber pill (`1.2.12 ready`).
  1. **General** (`sliders-horizontal`) — `Auto theme · Mint accent`
  2. **Media** (`music`) — `Notification access allowed`
  3. **Jellyfin** (`headphones`) — `Connected · DarkTower` (dot accent; or `Off` / `Pair again`)
  4. **Car data** (`car`) — `OBDLink MX+ · 82 km/h` (dot accent)
  5. **Security** (`lock`) — `PIN protection on` / `Off`
  6. **Updates** (`cloud`) — `Version 1.2.11` + amber `1.2.12 ready` badge when `updateAvailable`
- Tapping opens a dedicated detail screen with the same spine (`Back` → Hub, `Home` → Home), title + subtitle + status ribbon.

**Detail Screen Rules (all 6 categories):**
- Content area `1130×670 dp`; at most two large panels; rows `≥ 96 dp` tall; titles `28–34 sp` w800; helper text `20–22 sp` w600 muted (max one short line, no paragraphs); switches `CockpitSwitch` `112×64`; actions `CockpitButton` `68–86 dp`; never a scrolling micro-list.
- **General (Mockup 05):**
  - Left appearance panel `574 dp`: `Theme` (`Light`/`Dark`/`Auto` as three `136 dp` tall icon cards, `25 sp` labels; selected uses accent border/fill-soft); when `Auto`, two `78 dp` schedule pills `Dark 19:00` / `Light 07:00` wired to `ThemeController.nightStartMinutes` / `nightEndMinutes`; `Accent color` selector with six **`78 dp` circles** + `19 sp` names, `check` mark and white ring on the active choice. Changing accent persists through `ThemeController`/`SettingsRepository` as today.
  - Right panel `540 dp`: four `~158 dp` rows separated by `2 dp` dividers — `Keep screen awake` (`DisplayController`, 112×64 switch), `Show battery status` (`showBattery`, switch), `Home buttons` (`6 of 16 slots active` + `80 dp` `Edit` button opening the Home-buttons editor built from the same large-row language), `Home app` (`✓ Default` accent pill or `Set as default` pill using `RoleManager`).
- **Car data (Mockup 06 — consolidates OBD-II, Speed, Temperature):**
  - Top `OBD-II adapter` panel (`186 dp`): `92 dp` car icon chip, `OBDLink MX+` `34 sp`, `● Connected · Read-only` `24 sp` accent, paired Bluetooth address `21 sp` muted; `84 dp` `Change` button opens a full-screen 3-column Bluetooth device picker (preserving `Show all paired devices`, `Open Bluetooth settings` when Bluetooth is off, 3-attempt/12 s watchdog states, and never pairing inside CarDash).
  - Bottom two `~557×468 dp` panels:
    - **Show speed**: huge live preview **`112 sp` `82 km/h`**, `112×64` switch, `76 dp` segmented `OBD-II` / `GPS` source (same logic as `TelemetrySettingsController`; enabling GPS-only asks location permission on action, never on resume).
    - **Temperature**: **`110 sp` `18°C`** preview + caption `Turns red below 3°C as ice warning`, `112×64` switch, `76 dp` segmented `OBD-II` / `Weather` (source switch shown only when an OBD adapter is selected, per current rule).
- **Jellyfin detail (Mockup 07, light):**
  - Left `500 dp` server panel: headphones icon chip, `Connected · DarkTower`, `Signed in as wasp`, server URL, `Jellyfin on Home` switch row (`LauncherController` / Jellyfin configured gate), `86 dp` `Remove pairing` danger button. Quick Connect state uses the same panel: pairing code at **`56 sp` w800 tabular** (`8 dp` tracking), `84 dp` `Connect` / `Cancel` buttons, retry/backoff status line `22 sp`. Never username/password.
  - Right panel: **`Streaming quality`** as five `98 dp` cards (`Direct/Original`, `320`, `256`, `192`, `128 kbps`; accent fill on selected; applies to next album); **`Random genres`** chips (`Metal`, `Rock`, `Jazz`, `62 dp` tall, `24 sp`) + `72 dp` `Edit` button opening a full-screen 2-column genre picker modal (large rows + `64 dp` search + `58 dp` Save/Cancel); **`Playback notifications`** with `68 dp` `✓ Allowed` badge or `76 dp` `Allow` pill (Android 13+ request). Media detail screen separately hosts the notification-listener access row (`Allowed` status + `Open settings` button) with the existing read-only explanation.
- **Media detail:** `Now playing access` panel with status `Allowed` / `Grant access` `84 dp` button (opens Android notification access), explanation `Title and progress only; never notification content`, and current active MediaSession readout. No new permissions.
- **Security detail:** `PIN protection` status (`On`/`Off`) and `Set PIN` / `Change PIN` / `Remove PIN` `84 dp` buttons opening the landscape PIN setup flow; cold-start-only note (`20 sp`). Remove is disabled with explanation when a PIN is not set.
- **Updates detail:** current version, `Check for updates` `84 dp` button, non-blocking result line, `Update to 1.2.12` primary `84 dp` button when available, release-notes summary in `22 sp`, never installs silently.

---

### 4.3 Jellyfin — Split Media App (`lib/features/jellyfin/`)

**Browse (`jellyfin_dashboard_screen.dart`, redesigned — Mockup 08):**
- Shell: spine (`Back` → Home, `Home` → Home), title `'Jellyfin'` + subtitle `'DarkTower · 412 albums'`, status ribbon.
- **Left persistent Now Playing deck (`356 dp` wide, full height):**
  - `254×254 dp` cover with accent frame + `'Now playing'` pill and `46 dp` accent volume badge.
  - Track title `33 sp` w800, `'Paradise Lost · Device'` `23 sp` w600 muted.
  - Seek row: `19 sp` elapsed/remaining times around a `12 dp` track with `28 dp` thumb.
  - Transport: `66 dp` prev/next + **`88 dp` solid accent play/pause**.
  - Volume row: `64×64 dp` `−`/`+` buttons + `12 dp` slider + `24 sp` `%`. Reflects `JellyfinPlaybackController` or system media using existing precedence.
- **Right library (`flex`, `16 dp` gap):**
  - Top row `72 dp`: pill **tab control** (`Albums` active accent fill, `♥ Favorites`, `Artists` disabled dashed) + `72 dp` raised `Shuffle` pill (`24 dp` icon, `24 sp` w800; replaces `34×34 dp` shuffle circle). Favorites refreshes on selection and after album page closes.
  - **`Recently played`** (`30 sp` w800) → **3-column grid** (`14 dp` gap, `~243 dp` square covers, `24 dp` radius, `2 dp` border; active playing cover accent border + `44 dp` badge), album title **`24 sp` w800**, artist **`20 sp` w600 muted**. Selecting a Random album re-rolls Random after playback starts; sections `Recently played`, `Recently added`, `Random` live in one vertical scroll with full-height rows (no vertical squashing).
  - **Favorites tab:** same 3-column grid; centered `28 sp` `'No favorites'` empty state; album page heart toggles server favorite and refreshes on close.
- All Jellyfin 12.2 API calls, header/token storage, Quick Connect and backoff behavior are untouched.

**Album Player (`jellyfin_album_screen.dart`, redesigned — Mockup 09):**
- Shell: spine (`Back` → Jellyfin Browse, `Home` → Home), title `'Device (2013)'` + subtitle `'Device · 10 tracks'` (ProductionYear suffix rule preserved), status ribbon.
- **Left player panel (`520 dp`, full height):**
  - `276×276 dp` cover (radius `28`, `2.5 dp` borderStrong).
  - Title **`40 sp` w800** + `'Track 2 of 10'` `21 sp` muted; artist `24 sp` w600 muted.
  - Seek row: `21 sp` elapsed / total times around a `13 dp` track with `32 dp` thumb; seek on release through `JellyfinPlaybackController.seek`, local drag value keeps thumb stable.
  - Transport row: `76 dp` favorite heart (`heart-filled` accent when favorited, `2.5 dp` accent border), `78 dp` previous, **`106 dp` play/pause**, `78 dp` next (centered as a 3-button cluster; heart at left corner).
  - Volume row: `70×68 dp` `−`, `Expanded × 68 dp` `Mute/Unmute`, `70×68 dp` `+` (no surrounding volume card, matching current album-page behavior).
- **Right tracklist panel (`flex`, full height):**
  - Header `'Tracks'` `30 sp` w800 + `'6 of 10 · 34 min'` `21 sp` muted.
  - Full-height rows (`~96 dp` each, `16 dp` horizontal padding): index `23 sp` w700 dim, track title **`28 sp` w800** active / `w600` normal, active `20 dp` equalizer, duration `23 sp` w700. Active row: `accentSoft` fill + `2.5 dp` accent border + `19 dp` radius.

---

### 4.4 All Apps — App Deck (`lib/features/apps/all_apps_screen.dart`, Mockup 10)

- Shell: spine (`Back` → Home, `Home` → Home), title `'Apps'` + subtitle `'18 installed'`, center **search pill** (`360×74 dp`, `23 dp` radius, `28 dp` search icon, `24 sp` placeholder), status ribbon (`Home` already in spine).
- **`3×4` App Deck grid** (`14 dp` gap, each card `~367×157 dp`, radius `24`, `surfaceStrong` + `2.5 dp` borderBright):
  - `80×80 dp` colored app-icon chip (radius `22`, `42 dp` white glyph) + **`28 sp` w800 app name**.
  - Pinned apps display an `'On Home'` accent pill (`16 sp` w800, accent border/fill-soft) beneath the name.
  - Scrolls vertically for more than 12 apps; long-press to pin/unpin or open options preserved from current `all_apps_screen.dart` (`showPinnedAppMenu` / `app_picker_sheet`).

**App Picker Overlay (`app_picker_sheet.dart`, Mockup 11):**
- Replaces the narrow phone bottom sheet with a **full-screen tablet overlay**: `16 dp` inset panel (`1248×768 dp`, radius `34`, `2.5 dp` borderStrong, shadow).
- Header `82 dp`: `'Choose navigation app'` `42 sp` w800 + subtitle `'Currently Google Maps · Tap to assign'` `21 sp` muted; right: **`80 dp` `Clear slot` danger button** and **`80 dp` `✕ Close` raised button** (replaces tiny `40 dp` circle).
- Search bar `76 dp` (`30 dp` icon, `25 sp` text).
- **`3×3` grid** (`14 dp` gap, cards `~386×165 dp`, radius `26`): `74×74 dp` colored icon chip, `27 sp` w800 app name (no truncation), `Current` accent tag under the name on the assigned app, `40 dp` check circle or chevron. Tapping assigns immediately and dismisses.

**Pinned App Actions & Icon Picker (`lib/features/home/pinned_app_actions.dart`):**
- Same full-screen overlay style: header `42 sp` with `80 dp` `Close`; action list `96 dp` rows (`Rename`, `Change icon`, `Remove`, `28 sp` w800 + `36 dp` icons); icon picker `3×3` grid of `386×165 dp` cards with `56 dp` stylized icons and `24 sp` labels.

---

### 4.5 PIN Lock, PIN Setup & Night Screen (`lib/features/lock/`, Mockup 12–13)

**Lock Screen (`lock_screen.dart`, `pin_pad.dart` — Mockup 12):**
- **Split layout** (`padding 38 46`, `40 dp` gap): left context column, right **keypad plinth**.
- Left: `3×3` accent brand dots + `'CarDash'` `34 sp` w800; **`158 sp` w800 clock** (`-6.5` tracking, `0.84` line-height); date `36 sp` w700 muted; temperature pill `30 sp` w800 in `surface` + `2 dp` borderStrong; footer `'PIN is requested once on cold start.'` `22 sp` dim.
- Right plinth (`548 dp` wide, full height, radius `36`, padding `26 34`):
  - Header `'Enter PIN'` `40 sp` w800 + `58 dp` lock icon chip.
  - Four `38 dp` PIN dots (`22 dp` gap, accent fill when entered).
  - **`3×4` keypad grid** (`14 dp` gap, keys `~149×122 dp`, radius `26`, raised `surfaceStrong`, **`54 sp` w800 digits**; backspace `46 dp` icon). No confirm button — auto-submits on 4 digits, clears on error as today.
- **`PinSetupScreen`:** reuses the same split layout and spine-free header, replacing Back with a `76 dp` top-left **Back pill** (`arrow-left` + `Back`, `26 sp` w800) on this standalone route; step chip (`1 of 2` / `2 of 2`) at `24 sp` beside `'Enter PIN'`. Cold-start-only unlock rule and `PinService` logic untouched; plaintext PIN never stored/logged/displayed.

**Night Screen (`night_mode_overlay.dart`, Mockup 13):**
- Full black (`#000000`), dim clock **`216 sp` w400** (`20%` white), date `40 sp` (`13%`), temp `34 sp` (`11%`), `'Tap anywhere to dismiss'` `24 sp` (`8%`).

---

## 5. Design Tokens (`lib/core/theme/`)

### 5.1 Color Tokens (`app_colors.dart`)

| Token | Dark | Light | Use |
|---|---|---|---|
| `canvas` | `#0A0E11` | `#EDECE5` | Screen background |
| `canvasDeep` | `#06090B` | `#E4E2D8` | Gradient end |
| `surface` | `#12191F` | `#F8F7F1` | Passive panels |
| `surfaceStrong` | `#18232B` | `#FFFFFF` | Raised buttons, tiles, inputs |
| `surfaceLayer` | `#1F2C36` | `#EFEEE7` | Icon chips inside raised tiles |
| `border` | `#24323C` | `#D3D1C5` | Panel stroke (`2 dp`) |
| `borderStrong` | `#3F5563` | `#A3A79E` | Button/tile stroke (`2.5 dp`) |
| `borderBright` | `#557082` | `#6D7975` | Settings & key buttons |
| `ink` | `#F4F8F7` | `#0F1719` | Primary text (`>15:1`) |
| `inkMuted` | `#AEBDC6` | `#435357` | Secondary text (`>8:1`) |
| `inkDim` | `#728591` | `#67777B` | Disabled / tertiary only |
| `danger` | `#FF7E70` | `#B32B1D` | Ice warning, destructive |
| `dangerSoft` | `rgba(255,126,112,.15)` | `rgba(179,43,29,.12)` | Danger fill |
| `warning` | `#FFD166` | `#C98A00` | Update dot, update badge |

**Accent families (`AccentChoice` keys preserved for `SettingsRepository` compatibility; display names refreshed):**

| Choice | Dark accent | Dark ink-on-accent | Dark fill-soft | Light accent |
|---|---|---|---|---|
| Mint (default, existing green key) | `#6BE8BE` | `#042119` | `#103329` | `#11795B` |
| Sky | `#74B9FF` | `#041528` | `#11263D` | `#1F5FD1` |
| Amber | `#FFB55C` | `#241302` | `#3B2810` | `#9A5C00` |
| Rose | `#FF8CA8` | `#2B0612` | `#3E1A26` | `#A82B55` |
| Violet | `#B7A4FF` | `#12082F` | `#291E4C` | `#5C38C0` |
| Teal | `#5CE0D6` | `#031816` | `#0F3632` | `#086861` |

### 5.2 Typography Scale (`app_theme.dart`, Manrope)

| Token | Size / Weight | Usage |
|---|---|---|
| `displayHero` | 158 sp / w800 (`-6.5`) | PIN lock clock |
| `displayClock` | 84 sp / w800 (`-3.2`) | Home clock |
| `displaySpeed` | 100 sp / w800 (`-4.0`) | Radial speed gauge (102 dp arc, ≥32 dp clearance) |
| `displayMetric` | 110–112 sp / w800 (`-4`) | Car-data preview numbers |
| `displayNight` | 216 sp / w400 (`-8`) | Night screen dim clock |
| `headlineLarge` | 46 sp / w800 (`-1.2`) | Subpage titles |
| `headlineMedium` | 40–42 sp / w800 | Pickers, album title, Enter PIN |
| `headlineSmall` | 34–36 sp / w800 | Media title, hub tiles, section titles |
| `titleLarge` | 30–33 sp / w800 | Settings row titles, now-playing, tabs |
| `titleMedium` | 26–28 sp / w800 | App names, tracklist titles, buttons |
| `titleSmall` | 23–25 sp / w800 | Pins, labels, chips, times |
| `bodyLarge` | 21–22 sp / w600 | Secondary metadata, subtitles |
| `bodyMedium` | 19–20 sp / w600 | Small captions, on-image badges |
| `bodySmall` | 16–18 sp / w700 | Absolute floor (pinned badges, picker tags, small labels) |

All live numeric text uses `FontFeature.tabularFigures()`.

---

## 6. Responsive Breakpoints (`lib/core/theme/layout_scale.dart`)

| Tier | Viewport | Outer padding | Spine | Header / ribbon | Home left col | Tile grid | Scale |
|---|---|---|---|---|---|---|---|
| Standard 10" | `w ≥ 1120 && h ≥ 740` | `14–18 dp` | `108 dp` | `88 / 84 dp` | `500 dp` | 2×3 pilot / 4×4 dense | `1.00×` |
| Wide 16:9 | `w ≥ 1120 && h < 740` | `12–16 dp` | `98 dp` | `80 / 76 dp` | `472 dp` | 2×3 pilot / 4×4 dense | `0.92×` |
| Compact | `w < 1120 || h < 660` | `10–12 dp` | `86 dp` | `72 / 68 dp` | `416 dp` | 2×3 pilot / 4×4 dense | `0.80×` |

Every screen must render overflow-free (`tester.takeException() == null`) at `1280×800`, `1280×720`, and `1024×600`, in both 6-tile and 16-tile Home configurations, dark and light themes.

---

## 7. Implementation Roadmap (File-by-File)

### Phase 1 — Tokens, Controls & Shared Shell
- **Rewrite:** `lib/core/theme/app_colors.dart` (Deep Petrol tokens + refreshed accents), `lib/core/theme/app_theme.dart` (type scale, radii, slider theme).
- **Create:** `lib/core/theme/layout_scale.dart`, `lib/core/widgets/navigation_spine.dart`, `lib/core/widgets/subpage_header.dart`, `lib/core/widgets/status_ribbon.dart`, `lib/core/widgets/cockpit_panel.dart`, `lib/core/widgets/cockpit_button.dart`, `lib/core/widgets/cockpit_switch.dart`, `lib/core/widgets/cockpit_segmented.dart`.
- **Remove:** `lib/features/jellyfin/widgets/jellyfin_back_button.dart`, `lib/features/jellyfin/widgets/jellyfin_status_strip.dart` (migrate all references/tests to `NavigationSpine` + `StatusRibbon`).

### Phase 2 — Home Cockpit
- **Rewrite:** `lib/features/home/home_screen.dart` (3-zone frame), `clock_block.dart` → `clock_bar.dart`, `status_cluster.dart` (status pill + standalone Settings button), `obd_card.dart` + `gps_speed_card.dart` → `speed_pod.dart` (radial arc + source pill + throttle), `volume_card.dart` → `media_deck.dart`, `shortcut_grid.dart` + `shortcut_tile.dart` → `launch_grid.dart` + `launch_tile.dart`, `night_mode_overlay.dart`.
- Preserve all controller logic: `SystemController`, `ObdController`, `GpsSpeedController`, `WeatherController`, `TelemetrySettingsController`, `DisplayController`; no changes to bridges, settle window, fixed-volume banner, diagnostics overlay, equalizer exclusivity, or night-mode gesture.

### Phase 3 — Settings Hub & Detail Panels
- **Create:** `settings_hub_screen.dart`.
- **Rewrite as detail screens/panels:** `settings_screen.dart` → `general_settings_screen.dart` (+ `home_buttons_screen.dart`), `jellyfin_settings_card.dart` → `jellyfin_detail_screen.dart`, `obd_settings_card.dart` + `speed_settings_card.dart` + `temperature_settings_card.dart` → `car_data_screen.dart`, plus `media_settings_screen.dart`, `security_settings_screen.dart`, `updates_settings_screen.dart`.
- **Rewrite:** `settings_widgets.dart` (hub tile, panel rows, switches, segmented controls, buttons), `jellyfin_genre_dialog.dart` → full-screen 2-column genre overlay, Bluetooth picker inside `car_data_screen.dart` as a full-screen 3-column overlay.
- Keep Quick Connect (`JellyfinController`), audio-quality persistence, genre OR-filter, notification permission prompts, OBD adapter lifecycle/picker rules, updates download/install flow, and `SettingsRepository` keys unchanged.

### Phase 4 — Jellyfin, Apps, Pickers, PIN & Verification
- **Rewrite:** `lib/features/jellyfin/jellyfin_dashboard_screen.dart` (split browse), `jellyfin_album_screen.dart` (split player), `lib/features/apps/all_apps_screen.dart` (App Deck), `lib/features/apps/app_picker_sheet.dart` (full-screen 3-column overlay), `lib/features/home/pinned_app_actions.dart` (overlay menus + icon picker), `lib/features/lock/lock_screen.dart`, `pin_setup_screen.dart`, `pin_pad.dart` (split keypad layout).
- **Tests:** update widget tests for new keys/structure; add viewport matrix (`1280×800`, `1280×720`, `1024×600`) overflow checks; keep existing behavior tests (PIN, Jellyfin API/playback, OBD, volume, theme/settings) passing.
- **Docs & media:** recapture `docs/screenshots/`, update `README.md`, `AGENTS.md`, and `docs/IMPLEMENTATION_PLAN.md` in the implementation commit as required by repo rules.

---

## 8. Preserved Invariants (No Functional Regressions)

- **Native & permissions untouched:** no Kotlin bridge (`LauncherBridge`, `SystemBridge`, `SyuVolumeBridge`, `TelemetryBridge`, `ObdService`, `MediaBridge`, `JellyfinPlaybackService`), manifest, HOME intent, landscape lock, or minSdk changes.
- **No behavior changes:** Quick Connect sole auth, secure token storage, Jellyfin 12.2 API contract, Media3 playback + reporter, FYT/Syu volume + 1.6 s settle window, OBD background persistence + serialized Bluetooth worker + bounded retries, GPS fallback + permission prompt only on enable, weather Open-Meteo, cold-start-only PIN, update release check/installer, exclusive Music/Jellyfin equalizer, night mode (tap anywhere, no brightness change), and 10-minute onboarding hint all stay intact.
- **Removed 1.2.10 fuel economy** is not reintroduced anywhere.
- **Performance:** no large blur layers, no continuous decorative animations; only the existing playing equalizer and press-scale feedback (`110 ms`).
- **Accessibility keys:** `Key('settings-update-dot')`, `ValueKey('jellyfin-album-cover')`, `ValueKey('jellyfin-album-progress-card')`, `ValueKey('jellyfin-album-track-list')`, and status/ribbon test hooks are preserved or migrated cleanly with updated tests.

---

## 9. Approval Checklist

1. Does the **Cockpit Home** direction (radial speed arc + full-width media deck left, 2-column horizontal pilot tiles right, full-width top bar with standalone Settings button) match the complete redesign you want?
2. Confirm the **fixed left Navigation Spine** (`108 dp` rail with `92×116 dp` Back and Home tiles) on every subpage, plus the framed `84 dp` status ribbon top-right.
3. Confirm **Settings becomes a 6-tile Hub** (General, Media, Jellyfin, Car data, Security, Updates) opening dedicated large-control panels instead of a single scrolling list.
4. Confirm **Jellyfin becomes a split app** (persistent Now Playing deck + 3-column library on browse; player + full-height tracklist on album).
5. Confirm **All Apps 3×4 horizontal App Deck**, full-screen 3-column picker overlays, split PIN keypad, and enlarged night screen before implementation begins.
