# CarDash Obsidian & Ceramic — Applied UI Design Reference

> **Status:** applied on `ui-sleek-modern` (evolved from Mica 1.3.1); retains the `1.12×` interface type scale, 18 sp caption floor, and full-width subpage layout. This document describes the implemented CarDash interface. Jellyfin is not part of CarDash and is absent from the code, settings, permissions and navigation. Older mockups in `docs/redesign/` are planning history only; current screenshots live in `docs/screenshots/`.
>
> **Target:** 10-inch landscape car tablet (`1280×800`), scaling cleanly to `1280×720` and `1024×600`.

---

## 1. Design Direction — "Obsidian & Ceramic"

CarDash keeps the cockpit architecture — one Home canvas, an instrument column on the left, an adaptive Launch Deck on the right, and a shared subpage shell — and upgrades every surface to the sleek modern **Obsidian & Ceramic** visual system:

1. **Neutral graphite & porcelain chrome.** Neutral Obsidian dark (`#07080B` canvas, `#101318` plinths, `#171B22` raised touch surfaces) and Ceramic light (`#E6EBF3` canvas, `#F4F7FB` plinths, `#FFFFFF` raised surfaces) remove muddy navy haze so live readings, active signals and tonal shortcut plates pop with clarity.
2. **Machined edges & top-lit depth.** Passive plinths carry subtle vertical satin depth and `1 dp` hairlines. Raised interactive tiles add a top-lit anodized vertical gradient, a `1 dp` top-edge specular highlight rim, and grounded contact + ambient shadows.
3. **Capsule utility chrome + architectural tiles.** Top-bar status pills, Settings button, Back buttons, search fields, StatusRibbon and status badges use full capsule (`999`) geometry, contrasting cleanly against `16–24 dp` architectural tiles, panels and overlays.
4. **Precision cockpit details.** The Speed Pod gains a soft top ambient glow behind live speed and a 16-segment OBD-II throttle meter; Media Deck gains a radial-lit cover tile, live playback status dot, sculpted circular transport keys and `10 dp` volume track; Settings Hub tiles are color-coded by category for instant peripheral recognition.

### Visual identity

- **Themes:** **Obsidian dark** (`#07080B` canvas, `#101318` panels, `#171B22` raised surfaces) and **Ceramic light** (`#E6EBF3` canvas, `#F4F7FB` panels, `#FFFFFF` raised surfaces).
- **Accent:** **Mint** (`#38E5B8` dark / `#0B7A5C` light) by default, with six persisted choices: Mint (`green` key), Sky, Amber, Rose, Violet, Teal. Accent is reserved for active/selected controls, live readings and states.
- **Tonal shortcut plates:** Navigation uses Sky, Music uses the active accent, Radio uses Amber, All apps uses Violet; Settings Hub uses General (accent), Media (violet), Car data (sky), Security (rose), Updates (amber). Tints use bordered squircle plates (`28%` radius) with subtle top-wash gradients.
- **Typography:** bundled **Manrope** with variable weights; w700 titles and w800 readings, w500–w600 metadata, tabular figures on live numbers.
- **Shape & depth:** `999` capsule radii on utility/status/Back/search chrome; `14–16 dp` buttons and segmented trays, `16–22 dp` tiles and cards, `22 dp` Home instrument pods, `24 dp` overlays and lock plinth. Hairline strokes are `1.0 dp`; selected outlines are `1.5 dp`. No blur layers, no 2.5 dp outlines, no 30 dp panel radii.
- **Motion:** short implicit transitions (`140–200 ms`) for fades, switches, segmented selection and press scale. No continuous decorative animation; the Music equalizer runs only while another app is actively playing.

---

## 2. Applied Screenshots

Flutter-rendered from the applied widgets. `home-16.png` and `settings-hub-compact.png` are `1024×600`; the rest are `1280×800`.

| Home · dark | Home · light |
|---|---|
| ![Home dark](docs/screenshots/home-dark.png) | ![Home light](docs/screenshots/home-light.png) |

| Compact 16-button Home | Compact Settings Hub |
|---|---|
| ![Home 16](docs/screenshots/home-16.png) | ![Settings hub compact](docs/screenshots/settings-hub-compact.png) |

| Settings Hub | General |
|---|---|
| ![Settings hub](docs/screenshots/settings-hub.png) | ![General](docs/screenshots/settings-general.png) |

| Home buttons | Car data |
|---|---|
| ![Home buttons](docs/screenshots/settings-home-buttons.png) | ![Car data](docs/screenshots/settings-car-data.png) |

| Media | Security |
|---|---|
| ![Media](docs/screenshots/settings-media.png) | ![Security](docs/screenshots/settings-security.png) |

| Updates | All Apps |
|---|---|
| ![Updates](docs/screenshots/settings-updates.png) | ![All apps](docs/screenshots/all-apps.png) |

| App Picker | Bluetooth adapter picker |
|---|---|
| ![App picker](docs/screenshots/app-picker.png) | ![Bluetooth picker](docs/screenshots/bluetooth-picker.png) |

| Pinned app menu | Pinned icon picker |
|---|---|
| ![Pinned menu](docs/screenshots/pinned-app-menu.png) | ![Pinned icon picker](docs/screenshots/pinned-app-style.png) |

| PIN lock | PIN setup |
|---|---|
| ![PIN lock](docs/screenshots/pin-lock.png) | ![PIN setup](docs/screenshots/pin-setup.png) |

**Night screen:**

![Night screen](docs/screenshots/night-mode.png)

---

## 3. Navigation Model & Shared Shell

### 3.1 Screen graph

```
Home (Cockpit)
 ├── Settings Hub ─┬── General ── Home buttons
 │                 ├── Media
 │                 ├── Car data (OBD-II + Speed + Temperature)
 │                 ├── Security ── PIN setup
 │                 └── Updates
 ├── All Apps
 ├── App Picker / Pinned app menu / Pinned icon picker / Bluetooth picker  (full-screen overlays)
 └── Night Screen (long-press empty Home background)
PIN Lock (cold start only) / PIN Setup (standalone security route)
```

### 3.2 Subpage shell

Every subpage uses `SubpageShell` (`lib/core/widgets/subpage_shell.dart`): a single header row across the full width, then the body directly below with no left rail.

- **Header** (`subpage_header.dart`): height `84 / 74 / 66 dp`; starts at the left with a raised **`Back` button** (`CockpitButton` `l.dp(56)` tall, `14 dp` radius, `24 dp` arrow + `21 sp` w700 label, `16 dp` horizontal padding), then the title group (`46 sp` w700 `-1.1` tracking + optional `18 sp` w500 muted subtitle) or centered slot for search, and the `StatusRibbon` pinned right.
- **Body:** starts below the header with `LayoutScale.gap` (`12 / 11 / 10 dp`) and extends the full content width — no left navigation column, no Home button, no center dots.
- **Status Ribbon** (`status_ribbon.dart`): height `74 / 64 / 60 dp`, `18 dp` radius, flat `surface` fill with `borderStrong` hairline, `18 dp` horizontal padding, `1×24 dp` dividers with `13 dp` side margins.
  - Time `32 sp` w800 tabular (`-0.8`).
  - Optional speed `30 sp` w800 accent + `16 sp` `km/h` muted.
  - Optional temperature icon `21 dp` + `28 sp` w800; switches to `danger` below `3°C`.

### 3.3 Shared controls

| Component | Applied Mica spec |
|---|---|
| `CockpitPanel` | Default `20 dp` radius, `1.25 dp` hairline, `20 dp` default padding. Passive = `flatSurface` (`surface` + `border`). Touch/selected = `raisedSurface` (`surfaceStrong`, diagonal sheen at 0/52/100% stops, short shadow, optional accent glow). Optional press scale `0.985`. |
| `CockpitButton` | Default height `66 dp`, `14 dp` radius, w700 `22 sp` label, `24 dp` icon. Variants: **primary** (accent gradient + glow), **raised** (mica sheen, `surfaceStrong`), **danger** (`dangerSoft` fill + `38%` danger stroke), **ghost** (transparent + `borderStrong`). Disabled opacity `0.42`. |
| `CockpitSwitch` | `104×58 dp` at standard, `44 dp` knob, `1.25 dp` hairline, `160 ms` ease-out. Off = `surfaceLayer` + `borderStrong`; on = accent fill with `accentInk` knob and accent check icon. |
| `CockpitSegmented` | `14 dp` outer radius with `surfaceLayer` tray, `4 dp` inset, `52 dp` option height, `10 dp` inner radius, `21 sp` w700 labels, accent selected fill with soft glow, optional sublabel. |
| `AppChip` | Real app icon bytes when available; otherwise a deterministic tonal plate (`24%` icon-size radius, `54%` fallback glyph) seeded by package name. |
| `BrandDots` | `3×3` accent dot grid; used as the brand mark on the lock and PIN setup screens. |
| `Pressable` | Unified touch feedback (`~0.96–0.985` scale, short duration) and semantics label for tappable surfaces. |

---

## 4. Screen Specifications

### 4.1 Home — Cockpit (`lib/features/home/`)

**Frame:** outer padding `18/16 dp` standard (`16/12` wide, `12/10` compact). Top bar `88 dp`; body gap `12 dp`; left column `492 / 464 / 404 dp`; launch deck fills the remaining width.

**Top bar (`clock_bar.dart`, `status_cluster.dart`):**
- **Clock:** `82 sp` w800 tabular, `-3.4` tracking, `0.86` height. Beside it: date `23 sp` w600 muted and optional temperature tag (`20 sp` w700 + `18 dp` thermometer, `10 dp` radius, `1.25 dp` border; danger fill/stroke/text below `3°C`).
- **Status pill:** `76 dp` tall, `16 dp` radius, flat `surface` + `borderStrong`; `28 dp` WiFi icon, divider, battery glyph (`38×20 dp`), `26 sp` w700 percentage, optional `22 dp` charging bolt. Battery turns accent while charging and danger at `≤15%` while discharging.
- **Settings button:** `76 dp` tall raised pill (`16 dp` radius), `28 dp` accent gear + `26 sp` w700 `Settings`. Yellow `16 dp` update dot at top-right when an update is available (`Key('settings-update-dot')`).
- Both clusters scale down inside `FittedBox` to avoid overflow.

**Left instrument column:**
1. **Speed Pod** (`speed_pod.dart`, `264 dp` tall):
   - Header: `Speed` `19 sp` w600 muted + source pill (`accentSoft`, `8 dp` radius, accent dot + `16 sp` w700 `OBD-II` / `GPS`).
   - Center: clean **`100 sp` w800** digital speed readout with `21 sp` w600 `km/h` beneath, fitted down for three-digit values.
   - **No gauge arc/ellipse.** **No GPS caption.**
   - OBD-II mode adds the bottom throttle row: `19 sp` w600 `Throttle`, `8 dp` rounded track (`borderStrong`) with accent fill, `22 sp` w700 percentage. GPS mode leaves that row empty and keeps the same pod height.
   - Hidden entirely when speed is turned off; the Media Deck expands into the freed space.
2. **Media Deck** (`media_deck.dart`, fills the remaining height):
   - `LayoutBuilder` scales content with `s = min(1.0, min((maxW-40)/456, (maxH-32)/340)).clamp(0.56, 1.0)`. Panel padding `20×16 dp × s`.
   - Row 1 (`150 s` tall): cover tile `132 s` with tonal concentric ring; kicker `Now playing`/`Paused` `17 sp` w700 accent or muted; track title `31 sp` w700 in `MarqueeText` (scrolls only while playing); artist `21 sp` w500 muted.
   - Row 2: centered transport — `70 s` previous circle, `92 s` solid accent play/pause circle with `accentInk` glyph, `70 s` next circle.
   - Row 3: volume fader — `−` / `+` raised buttons (`max(46, 66 s) × max(46, 64 s)`), `Volume` label with mute icon, `30 sp` w700 percentage (`?` while unconfirmed), `Slider` with accent track/thumb and `borderStrong` inactive track. Long-press on the volume region toggles raw volume diagnostics; fixed-volume banner and unconfirmed settle behavior are preserved.

**Right Launch Deck (`launch_grid.dart`, `launch_tile.dart`):**

| Buttons | Columns | Style | Gap | Chip / icon | Title | Subtitle |
|---|---|---|---|---|---|---|
| 1–4 | 2 | `hero` vertical | `14 dp` | `104 / 50 dp` | `32 sp` | `21 sp` |
| 5–6 | 2 | `pilot` horizontal | `14 dp` | `94 / 44 dp` | `30 sp` | `20 sp` |
| 7–9 | 3 | `mini` horizontal | `12 dp` | `60 / 29 dp` | `25 sp` | `18 sp` |
| 10–12 | 4 | `vertical` | `10 dp` | `68 / 34 dp` | `24 sp` | none |
| 13–16 | 4 | `dense` vertical | `9 dp` | `58 / 29 dp` | `22 sp` | none |

- Tile radii: `22 dp` hero, `20 dp` pilot, `18 dp` mini/vertical/dense. Chip radius = `24%` of chip size. Icons scale by `l.scale`.
- **Labels never ellipsize:** title and subtitle each sit in a `FittedBox(fit: BoxFit.scaleDown)` around one `Text` with `maxLines: 1` / `softWrap: false`, so long app names shrink to fit instead of ending in `…`.
- **Tonal plates:** Navigation → Sky, Radio → Amber, All apps → Violet, Music → accent; real app icons sit on `surfaceLayer`; unassigned slots use a dashed accent border (`50%` accent) with `28 dp` accent `+` badge. Other fixed glyphs derive a stable tone from the fallback palette.
- **Active tile:** `accentSoft` fill, `1.5 dp` accent border, accent glow, accent chip with `accentInk` glyph, and compact `MusicEqualizer` anchored top-right.
- Rows share width; partial rows stay centered and bottom-anchored. Labels live inside the tile so the entire cell is one touch target.

**Night Screen (`night_mode_overlay.dart`):**
- Pure `#000000` full-screen overlay; long-press only on empty Home background, tap anywhere dismisses.
- Centered dim clock `216 sp` w400 (~`20%` white), date `40 sp` (~`13%`), thermometer + temperature `34 sp` (~`11%`), bottom hint `Tap anywhere to dismiss` `24 sp` (~`8%`). No brightness or wake-lock changes.

---

### 4.2 Settings — Hub & Detail Screens (`lib/features/settings/`)

**Settings Hub (`settings_hub_screen.dart`):**
- Layout: `3` tiles on the top row, `2` centered tiles on the bottom row, `16 dp` gaps; all fit without scrolling.
- Five tiles (no Jellyfin):
  1. **General** — `Dark/Light/Auto theme · Mint accent`
  2. **Media** — notification-access state with accent dot
  3. **Car data** — `Connected · 82 km/h` (or `OBD-II · Speed off`)
  4. **Security** — `PIN protection on` / `Off`
  5. **Updates** — `Version 1.2.11` + amber `1.2.12 ready` badge when available
- **Hub tile (`SettingsHubTile`):** `CockpitPanel` raised, `20 dp` radius, `22 dp` padding; `64 dp` accent-soft icon chip (`16 dp` radius, `34 dp` icon); `36 dp` circular chevron; title `32 sp` w700 (`-0.6`); subtitle `18 sp` w500 muted with optional `9 dp` status dot; optional amber badge. A `116 dp` tonal glyph watermark sits bottom-right at `5.5%` dark / `6.5%` light opacity.

**Shared detail language (`settings_widgets.dart`):**
- Panel radius `20 dp`, `1.25 dp` hairline, `surface` fill; edit rows use `SettingsRow` with `≥84 dp` height, `48 dp` neutral icon chip, `25 sp` w700 title and optional `18 sp` w500 muted subtitle.
- Dividers are `1 dp` `border`. Switches use `CockpitSwitch` (`104×58`); actions are `CockpitButton` (`50–60 dp` heights in settings panels).

**General (`general_settings_screen.dart`):**
- Two panels (`flex 574 : 540`) with an `l.gap` gutter.
- Left: **Theme** section (`Light` / `Dark` / `Auto` cards, `104 dp` tall, `16 dp` radius, selected `accentSoft` + accent border); in `Auto` mode the dark/light schedule pills appear; **Accent color** six `52 dp` swatches + `17 sp` labels with active check and accent ring.
- Right: rows for **Keep screen awake**, **Show battery status**, **Home buttons** (`Edit` raised button opens `HomeButtonsScreen`), **Home app** (`Default` accent pill or `Set as default`).

**Media (`media_settings_screen.dart`):**
- Single raised/flat shell panel. 64 dp accent music icon chip, `Now playing access` `28 sp` w700, subtitle `Title and progress only; never notification content.`, status pill `Allowed` / action `Grant access`; divider; `Active session` label + current media title/artist/package; `Open access settings` primary button (`60 dp`). no new permissions.

**Car data (`car_data_screen.dart`):**
- Top adapter panel (`116 dp` tall): `60 dp` accent-soft car chip, `OBD-II adapter` `26 sp` w700, status dot + `Connected · Read-only` / `Not connected`, selected adapter line, raised `Change` button (`56 dp`) opening the Bluetooth picker overlay.
- Bottom split panels:
  - **Show speed**: icon chip `42 dp`, `Show speed` `23 sp` w700, `CockpitSwitch`; centered `88 sp` w800 preview + `23 sp` unit; `Source` label + segmented `OBD-II` / `GPS` when an adapter is configured (otherwise `GPS speed · No OBD adapter selected`).
  - **Temperature**: same header pattern; centered `86 sp` w800 `18°C` preview (turns danger below `3°C`), caption `Turns red below 3°C as ice warning`; source segmented `OBD-II` / `Weather` only when configured and enabled; inline weather error if present.
- Enabling GPS/weather asks location permission only on that action; never prompts on resume.

**Security (`security_settings_screen.dart`):**
- Single panel: `64 dp` accent lock chip, `PIN protection` `28 sp` w700 with `On`/`Off` state, explanatory cold-start note, and `CockpitButton`s (`60 dp`) for `Set PIN` / `Change PIN` (primary) and `Remove PIN` (danger) opening the standalone PIN setup route.

**Updates (`updates_settings_screen.dart`):**
- Single panel: `64 dp` accent cloud chip, `CarDash updates` `28 sp` w700, `Version X is available.` or up-to-date line, non-blocking description of the GitHub release download + Android installer, `Update to X` primary button and `Release page`/`Check for updates` raised button. Never installs silently.

**Home buttons (`home_buttons_screen.dart`):**
- Fixed slot rows (Navigation / Music / Radio) with neutral icon chip, `25 sp` w700 title + app name subtitle, raised `Change` button, `CockpitSwitch` enable toggle.
- `Pinned apps` panel with `All apps is always shown` note, app chip `52 dp`, title/subtitle and danger `Remove` buttons; `Add app` opens the app picker. Up to 16 Home buttons including All apps.

**Bluetooth picker (`bluetooth_picker_sheet.dart`, full-screen overlay):**
- `16 dp` inset panel, `24 dp` radius, `surface` fill, `borderStrong` `1.25 dp` border.
- Header: `Choose OBD-II adapter` `34 sp` w700 + `Current: …` subtitle; `Find`/`Allow` raised/primary button and `Close` raised button (`58 dp`).
- Grid: `3` columns at `≥900 dp`, `2` below; card height `88 dp`, `16 dp` radius, `52 dp` icon chip, `22 sp` w700 name, `16 sp` address; selected card uses `accentSoft`, accent border/glow and accent check disc. `None` tile first; likely OBD adapters first, phones/headsets behind **Show all paired devices**; Bluetooth-off banner with **Open Bluetooth settings**; retry row and bounded connection states preserved.

---

### 4.3 Apps & Overlays (`lib/features/apps/`, `lib/features/home/pinned_app_actions.dart`)

**All Apps — App Deck (`all_apps_screen.dart`):**
- `SubpageShell(title: 'Apps', subtitle: '<n> installed')` with a centered search field (`maxWidth 340 dp`, `58 dp` high, `14 dp` radius, `21 sp` text, `surface` fill; magnifier icon left, clear button when non-empty).
- Body: `3`-column grid, `l.gap` gutters, row extent `max(available/4, 136 dp)`, scrollable for large app counts.
- Card: `CockpitPanel` raised, `16 dp` radius, padding `16×10 dp`, `AppChip` `64 dp`, app name `24 sp` w700 (up to 2 lines), `On Home` pill (`accentSoft`, `8 dp` radius, `15 sp` w700 accent) when pinned/fixed. Tap launches full-screen; long-press adds to Home; loading/error/empty states use the same tokens.

**App Picker overlay (`app_picker_sheet.dart`):**
- Full-screen `showHorizonOverlay` with `16 dp` inset panel (`24 dp` radius, `surface`, `borderStrong` `1.25 dp`).
- Header: `Choose <slot> app` `34 sp` w700 + `Currently X · Tap an app to assign` `18 sp` muted; right: danger `Clear slot` (`58 dp`) and raised `Close` (`58 dp`, `x` icon).
- Search field `58 dp` high, `14 dp` radius, `surfaceStrong` fill, `20 sp` text.
- Grid: `3` columns at `≥900 dp`, `2` below; card `118 dp` tall, `16 dp` radius, `AppChip` `56 dp`, app name `22 sp` w700 (2 lines), `Current` accent pill + accent check disc on selected, muted chevron circle otherwise. Selection assigns immediately and dismisses; clears/loads app list via existing `LauncherController` logic.

**Pinned app menu (`pinned_app_actions.dart`):**
- Full-screen overlay panel `24 dp` radius: header with `64 dp` app/icon chip, `34 sp` w700 title, `Home shortcut` subtitle, raised `Close` (`58 dp`), divider, then three `76 dp` rows: **Rename**, **Change icon**, **Remove** (danger styling with `dangerSoft` chip). Low-opacity `~5.5%` glyph watermark bottom-right.
- Rename dialog: max width `560 dp`, `22 dp` radius, `Rename shortcut` `28 sp` w700, `Only the Home label changes.` subtitle, `TextField` (`22 sp` w600, `surfaceStrong`, max 32 chars), raised `Cancel` + primary `Save` (`56 dp`).
- Pinned icon picker overlay: `24 dp` radius, `Change icon` `34 sp` w700, `Choose a stylized icon for …` subtitle, raised `Close`; grid `3`/`2` columns, card `108 dp` tall, `16 dp` radius, `42 dp` glyph, `19 sp` w700 label; `Default` first option; selected accent fill/border/glow; tap updates and dismisses.

---

### 4.4 PIN Lock, PIN Setup & Night Screen (`lib/features/lock/`)

**Lock screen (`lock_screen.dart`, `pin_pad.dart`):**
- Split layout with `40 dp` horizontal padding and `36 dp` gap: clock context left, keypad plinth right.
- Left: `BrandDots` `10 dp` + `CarDash` `28 sp` w700 muted; `Spacer`; clock `146 sp` w800 (`-6.2`, `0.84`), date `30 sp` w600 muted; optional temperature pill (`24 sp` w700, `12 dp` radius, `1.25 dp` border); `Spacer`; footer `PIN is requested once on cold start.` `18 sp` w500 dim.
- Right plinth: `520 dp` wide, `24 dp` radius, `CockpitPanel` flat, padding `26×20 dp`.
  - Header: `Enter PIN` `30 sp` w700 + `44 dp` accent-soft lock chip (`12 dp` radius).
  - `PinDots`: four `24 dp` ring dots, `16 dp` gap; filled dots use accent fill/border with a soft glow; error state uses danger color and a short shake; status line shows `Checking…` or cooldown/error text.
  - `PinKeypad`: `3×4` grid (`10 dp` gaps), raised keys (`14 dp` radius, no shadow), digits `44 sp` w700 tabular; backspace key uses `accentSoft` fill + accent icon. Auto-submits after four digits; 5 failures trigger the 30 s cooldown; PIN never stored/logged in plaintext.

**PIN Setup (`pin_setup_screen.dart`):**
- Standalone landscape route (`Set`, `Change`, `Remove` modes), same split layout. Top-left `Back` raised pill (`56 dp`), top-right step chip `1 of 2` / `1 of 3` (`18 sp` w600, `10 dp` radius).
- Left: brand dots + `CarDash`, centered step description in `28 sp` w600, footer note.
- Right: same `520 dp` plinth with dynamic step title (`Choose a PIN`, `Confirm your PIN`, `Enter current PIN`, `Choose a new PIN`, `Confirm your new PIN`) `30 sp` w700, `PinDots`, status line, and `PinKeypad`. Step transitions, mismatch/error shake and cold-start lock rules stay in `LockController`.

---

## 5. Design Tokens (`lib/core/theme/`)

### 5.1 Colors — `AppColors` (`app_colors.dart`)

| Token | Basalt dark | Mist light | Use |
|---|---|---|---|
| `canvas` | `#06090F` | `#E9EEF5` | Screen background |
| `canvasDeep` | `#03060A` | `#DDE5EF` | Background gradient end |
| `surface` | `#0E141D` | `#F4F7FB` | Passive panels, status pill |
| `surfaceStrong` | `#141C28` | `#FFFFFF` | Raised controls, tiles, inputs |
| `surfaceLayer` | `#1B2534` | `#E6EDF5` | Icon plates, segmented tray |
| `border` | `#192331` | `#D4DEEA` | Passive hairline |
| `borderStrong` | `#273548` | `#B8C6D8` | Raised/tile hairline |
| `borderBright` | `#4A617C` | `#7388A2` | High-emphasis edge |
| `ink` | `#F4F8FC` | `#0B1523` | Primary text |
| `inkMuted` | `#A8B7C9` | `#41526A` | Secondary text |
| `inkDim` | `#7C8FA6` | `#63758D` | Disabled/tertiary |
| `accent` (Mint default) | `#64EBC0` | `#0D7356` | Active/selected, live readings |
| `accentInk` | `#032019` | `#FFFFFF` | Text/glyph on accent fill |
| `accentSoft` | `#0E3A2F` | `#D7EFE7` | Selected fills, icon plates |
| `danger` | `#FF7A6E` | `#B3261E` | Ice warning, destructive actions |
| `dangerSoft` | `rgba(255,122,110,.15)` | `rgba(179,38,30,.12)` | Danger fill |
| `warning` | `#FFD166` | `#B57700` | Update dot/badge |
| `shadow` | `#000000` | `#0F1B2D` | Grounding shadow base |

**Surface helpers (`AppColors`):**
- `flatSurface(radius, borderWidth: 1.25, fill, stroke)` — single fill + hairline border, no shadow.
- `raisedSurface(radius, borderWidth: 1.25, fill, stroke, shadowed, glow)` — diagonal linear gradient from a lifted top-left stop through base to a darker bottom-right stop; border `borderStrong`; shadow blur `16` / offset `(0, 4)` with alpha `0.34` dark / `0.065` light; optional glow blur `18` / spread `-3` with accent alpha `0.22` dark / `0.14` light.
- `homeBackground(colors, brightness)` — full-bleed diagonal canvas gradient with a faint accent lift on dark.
- Dark themes apply a quiet accent tint (`2–3.5%`) to the canvas/surfaces so the selected accent is present without staining readings.

**Accent families (`AccentChoice`):**

| Choice | Storage key | Dark accent / ink / soft | Light accent / ink / soft |
|---|---|---|---|
| **Mint** (default) | `green` | `#64EBC0` / `#032019` / `#0E3A2F` | `#0D7356` / `#FFFFFF` / `#D7EFE7` |
| **Sky** | `blue` | `#7CB8FF` / `#04182E` / `#102B45` | `#2563D9` / `#FFFFFF` / `#DCE8FF` |
| **Amber** | `amber` | `#FFBF6B` / `#291603` / `#3A290F` | `#A15F00` / `#FFFFFF` / `#F8E6C6` |
| **Rose** | `rose` | `#FF8FB0` / `#2E0815` / `#401A29` | `#B02A5B` / `#FFFFFF` / `#F9DCE6` |
| **Violet** | `violet` | `#BCA8FF` / `#150A36` / `#2A2050` | `#613BC9` / `#FFFFFF` / `#E8E1FF` |
| **Teal** | `teal` | `#5EE6DB` / `#031A18` / `#0E3834` | `#08706A` / `#FFFFFF` / `#D4EEEB` |

### 5.2 Typography — Manrope (`app_theme.dart` + widget styles)

Positive interface font sizes are multiplied by `1.12` (`LayoutScale.textScale`) and floored at `18 sp`; the hero Speed Pod readout (`100 sp`) and Night clock (`216 sp`) keep their fixed display sizes. Sizes below are base `l.sp` values at `1280×800` before the 1.12 multiplier.

| Role | Size / weight | Where |
|---|---|---|
| Lock clock | `146 sp` / w800 (`-6.2`) | PIN Lock |
| Night clock | `216 sp` / w400 | Night overlay |
| Home clock | `82 sp` / w800 (`-3.4`) | ClockBar |
| Speed readout | `100 sp` / w800 (`-4.5`) | SpeedPod |
| Car-data previews | `88 / 86 sp` / w800 | Car data |
| Page title | `46 sp` / w700 (`-1.1`) | SubpageHeader |
| Overlay / picker title | `34 sp` / w700 | App picker, pinned menu, icon picker, Bluetooth picker |
| Hub tile / hub title | `32 sp` / w700 | Settings Hub tiles |
| Detail row / lock heading | `25–30 sp` / w700 | Settings rows, lock, PIN setup |
| App deck title | `24 sp` / w700 | All Apps cards |
| Tile labels | `30–32 sp` hero/pilot; `25 sp` mini; `24 sp` vertical; `22 sp` dense | LaunchTile |
| Metadata / subtitles | `18–23 sp` / w500–w600 | Dates, subtitles, helpers |
| Caption floor | `18 sp` minimum for positive `LayoutScale.sp` (after `1.12×` text scale) | All compact layouts |

All live numeric text uses `FontFeature.tabularFigures()`. Text theme defaults in `AppTheme` are base display 84/100/52, headline 42/38/32, title 28/24/21, body 20/18/16, labels 22/18/15, also multiplied by `1.12`; `Sliders` use an 8 dp track with `12 dp` radius thumb; inputs use `14 dp` radius and `1.25 dp` borders; snackbars float with `14 dp` radius.

### 5.3 LayoutScale (`layout_scale.dart`)

| Tier | Rule | Scale | Outer H/V | Gap | Header | Ribbon | Home left column |
|---|---|---|---|---|---|---|---|
| **Standard** | `w ≥ 1120 && h ≥ 740` | `1.00` | `18 / 16` | `12` | `84` | `74` | `492` |
| **Wide** | `w ≥ 1120 && h < 740` | `0.92` | `16 / 12` | `11` | `74` | `64` | `464` |
| **Compact** | `w < 1120 || h < 740` | `0.82` | `12 / 10` | `10` | `66` | `60` | `404` (`isCompact`) |

- `l.dp(value)` scales from the `1280×800` base; `l.sp(value)` applies `scale × 1.12` to positive font sizes and floors them at `18 sp`; `LayoutScale.scaledFont` applies the same rule to MediaDeck's local scale; negative tracking passes through with its sign preserved.
- The compact tier is the 10-inch readability pass: slimmer chrome and left column while keeping the 18 sp caption floor, `≥46 dp` volume steps and full touch targets.
- Required overflow matrix: `1280×800`, `1280×720`, `1024×600`; 6- and 16-button Home; dark and light themes; plus compact checks for All Apps, Home buttons, PIN lock/setup, App Picker, Pinned menu/icon picker and Bluetooth picker.

---

## 6. Implementation Map

| Area | Files |
|---|---|
| Theme tokens & scaling | `lib/core/theme/app_colors.dart`, `accent_choice.dart`, `app_theme.dart`, `layout_scale.dart` |
| Shared controls | `lib/core/widgets/cockpit_panel.dart`, `cockpit_button.dart`, `cockpit_switch.dart`, `cockpit_segmented.dart`, `status_ribbon.dart`, `subpage_header.dart`, `subpage_shell.dart`, `app_chip.dart`, `app_icon.dart`, `app_icon_image.dart`, `brand_dots.dart`, `pressable.dart`, `overlay_sheet.dart` |
| Home | `lib/features/home/home_screen.dart`, `clock_bar.dart`, `status_cluster.dart`, `speed_pod.dart`, `media_deck.dart`, `launch_grid.dart`, `launch_tile.dart`, `music_equalizer.dart`, `marquee_text.dart`, `home_hint.dart`, `night_mode_overlay.dart` |
| Settings | `lib/features/settings/settings_hub_screen.dart`, `settings_widgets.dart`, `general_settings_screen.dart`, `home_buttons_screen.dart`, `media_settings_screen.dart`, `car_data_screen.dart`, `bluetooth_picker_sheet.dart`, `security_settings_screen.dart`, `updates_settings_screen.dart` |
| Apps & overlays | `lib/features/apps/all_apps_screen.dart`, `app_picker_sheet.dart`, `lib/features/home/pinned_app_actions.dart`, `style_icon_choices.dart` |
| Lock & PIN | `lib/features/lock/lock_screen.dart`, `pin_setup_screen.dart`, `pin_pad.dart`, `lock_controller.dart` |
| Data & platform | `lib/data/models/`, `lib/data/services/`, `lib/data/repositories/settings_repository.dart` — behavior and persistence keys unchanged by the visual redesign |
| Verification & assets | `test/` widget/overflow tests; screenshots in `docs/screenshots/` |

### Applied rules (do not regress)

- **No radial speed ellipse/arc or GPS caption** in `SpeedPod`; the source pill and optional OBD-II throttle row carry the context.
- **No ellipsis on launch tile labels**; scale down inside a single-text `FittedBox` (never wrap a `Row` + `Expanded` in a `FittedBox` — unbounded width crash).
- **No thick 2.5 dp outlines, 30 dp panel radii, heavy blurs or decorative continuous animation.**
- **No left rail on subpages**: Back lives beside the title in `SubpageHeader`, and `SubpageShell` gives content the full width below the header.
- **No Jellyfin code, screens, settings, permissions, dependencies or Home tiles.**
- **No change to widget positions or core behavior** in the Mica pass: cold-start-only PIN, night overlay, OBD/GPS/weather sources, FYT/Syu volume settle window, media session polling, and GitHub release updates remain intact.
- Use `context.colors` and `context.layout` tokens everywhere; hard-code no palette colors in feature widgets.
