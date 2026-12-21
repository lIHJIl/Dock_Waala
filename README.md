# Dock Waala

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029%2B)-3DDC84?logo=android&logoColor=white)](https://developer.android.com)
[![Version](https://img.shields.io/badge/Version-0.4.3.2-00E676)](my-dock-app/pubspec.yaml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A clean, ad-free, offline-first **AMOLED desk standby clock** for **Android 10+ (API 29+)** built with Flutter.

Designed for phones sitting on a desk stand or nightstand, **Dock Waala** renders standby clock faces on a true `#000000` black canvas with mandatory OLED burn-in protection, Android-style customizable home pages, a built-in Pomodoro focus timer, and an Apple StandBy-inspired split-screen dashboard — with **zero ads, zero analytics, and zero background trackers**.

---

## Features

### 13 AMOLED-Safe Clock Faces & Custom Home Pages
Arrange your standby pages Android-launcher-style using **`HomePagesEditor`** (responsive `Wrap` grid with vertical scrolling, `Page X / Y` indicator, 6-dot drag reordering, and a swipeable live-preview Visual Grid Picker) across **13 clock faces** plus **Focus Timer** and **StandBy Split**:
1. **Minimal Digital** (`minimal_digital`) — Clean monospace clock (`JetBrainsMono`) with date
2. **Retro Flip** (`retro_flip`) — 3D split-flap flip clock animation
3. **Bold Condensed** (`bold_condensed`) — Stacked editorial poster display (`BebasNeue`) with vertical date/seconds rail
4. **Retro Pixel** (`pixel_matrix`) — Crisp `5×7` LED pixel-matrix clock (`Silkscreen`)
5. **Analog Dial** (`analog_dial`) — Custom-painted minimalist analog watch face
6. **Material 3** (`material_expressive`) — Burn-in-safe outlined stadium & rotated squircle clock
7. **Liquid Glass** (`liquid_glass`) — Specular-rimmed translucent standby face
8. **Year in Pixels** (`year_in_pixels`) — 365/366-day progress dot grid with year & month rings
9. **Roman Analog** (`roman_analog`) — Classic dial with Roman numerals & Roman year
10. **Tilted Bold** (`tilted_bold`) — Kinetic `±0.10 rad` tilted dual-layer display
11. **Sun & Weather** (`weather_dashboard`) — Moon phase, sunrise/sunset arc & extended Open-Meteo weather
12. **HUD Clock** (`performance_stats`) — Spaceship-style live battery, net speed, RAM, storage & FPS telemetry
13. **Pac-Man** (`pacman_clock`) — Classic arcade marquee pill (`Crackman`) with animated top-to-bottom Pac-Man chomp transitions

### Customization Studio & Surface System
* **Full-Screen Landscape Studio (`CustomizationStudio`):** Pairs a clamped `34%` `16:9` recessed `#000000` live preview bezel with elevated `StudioSurfaceTheme` option cards and `>= 48dp` accessible controls.
* **Color & Typography:** Categorized AMOLED palettes (*Soft*, *Pastels*, *Saturated*, *Neon*, plus *Randomise* and *Refresh color daily*), 6 bundled offline fonts (`JetBrainsMono`, `BebasNeue`, `Silkscreen`, `SpaceGrotesk`, `Fraunces`, `Crackman`), and per-face `FaceOverride` settings (colors, font, alignment).
* **Playback & Scroll:** Infinite page scrolling, auto-swipe (`Off` / `30s` / `1m` / `5m`), and `°C / °F` temperature unit toggle — all persisted offline via `DockPreferences` (`shared_preferences`).

### OLED Burn-In Protection & Adaptive Display
* **True-Black `#000000` Canvas:** OLED subpixels remain completely off for background areas on Standby faces.
* **Periodic Pixel Shift (`OledBurnInGuard`):** Smoothly shifts the entire stage within a bounded `±12dp` range on a configurable interval (default `60s`).
* **Subtle Burn-In Grid (`OledBurnInGrid`):** Optional `4×4` cached `ui.ImageShader` micro-grid overlay (`TileMode.repeated`) that flips phase every minute.
* **LTPO-Friendly Tick & Refresh Control:** `ClockTickScheduler` aligns updates to minute boundaries when seconds are hidden; `DisplayModeController` requests high refresh rate (`high`) for 3s on touch before returning to `auto`.
* **Night Dimming & Contrast Floor:** Adjustable dim opacity (`25%–100%`) with WCAG AA (`>= 4.5:1`) `subtleText` contrast at full brightness.

### Pomodoro Focus Timer & StandBy Split-Screen
* **Pomodoro Ring (`PomodoroRing`):** Responsive `LayoutBuilder` circular `CustomPainter` timer with `Work`, `Short Break`, and `Long Break` phases, `>= 48dp` controls, unified `Semantics`, and automatic daily session rollover.
* **StandBy Split-Screen (`StandBySplitScreen`):** `55:45` two-column landscape dashboard pairing `MinimalDigitalClock` with interactive `MediaWidgetCard`, `WeatherWidgetCard` (tap-to-retry & tap-to-open-settings), and `PomodoroController` status controls.

### Distraction-Free Controls
* Sticky immersive landscape mode (`sensorLandscape`), `WAKE_LOCK` (`FLAG_KEEP_SCREEN_ON`), and lock-screen visibility (`showWhenLocked` / `turnScreenOn`).
* Tap anywhere to reveal the auto-hiding floating toolbar (4s timeout) with smooth `240ms` idle/active scaling (`90%` ↔ `72%`), long-press Home shortcut to `StudioTab.pages`, and theme-aware `BatteryPill`.

---

## Privacy & Permissions

Dock Waala is **offline-first** and intentionally omits background auto-launch-on-charge services (`ACTION_POWER_CONNECTED` / overlay services).

| Permission / Access | Purpose | Required? |
| :--- | :--- | :--- |
| `WAKE_LOCK` | Keeps the screen awake while docked | Always (Core) |
| `INTERNET` | Fetches weather from Open-Meteo **only** when Weather is enabled | Opt-in feature |
| `BIND_NOTIFICATION_LISTENER_SERVICE` | Reads active `MediaSessionManager` playback state & sends play/pause/next/prev commands (`MediaListenerService.kt`) | Opt-in (User grants manually in Android Settings) |
| Location (`ACCESS_*_LOCATION`) | **Not requested** — Weather resolves coordinates from your chosen city name via Open-Meteo Geocoding | Never requested |

---

## Project Structure

```text
Dock_Waala/
├── build-dock-waala.bat         # One-click Windows APK builder (Debug/Release)
├── my-dock-app/                 # Flutter application (com.dockwaala.dock_waala)
│   ├── android/                 # minSdk 29, MainActivity.kt (channels + window flags), MediaListenerService.kt
│   ├── assets/fonts/            # 6 bundled fonts (BebasNeue, Crackman, Fraunces, JetBrainsMono, Silkscreen, SpaceGrotesk)
│   ├── lib/
│   │   ├── main.dart            # App entry -> StandbyScreen
│   │   ├── core/
│   │   │   ├── display/         # DisplayModeController
│   │   │   ├── storage/         # DockPreferences (shared_preferences)
│   │   │   ├── theme/           # AmoledTheme, StudioSurfaceTheme
│   │   │   └── widgets/         # OledBurnInGuard, OledBurnInGrid
│   │   └── features/
│   │       ├── battery/         # BatteryPill
│   │       ├── clock/           # ClockFaceRegistry, ClockTickScheduler, and 13 clock faces
│   │       ├── media/           # MediaControllerBridge, MediaWidgetCard
│   │       ├── pomodoro/        # PomodoroController, PomodoroRing
│   │       ├── settings/        # CustomizationStudio, HomePagesEditor, SettingsSheet, studio_controls
│   │       ├── standby/         # StandbyScreen, StandBySplitScreen
│   │       ├── stats/           # DeviceStatsService, PerformanceStatsFace (HUD Clock)
│   │       └── weather/         # WeatherService (Open-Meteo), WeatherWidgetCard
│   ├── test/                    # Unit & widget tests (28 test suites, 54 tests)
│   └── pubspec.yaml             # Version 0.4.7+17 (Display: 0.4.3.2), Dart SDK ^3.14.3
├── SPEC.md                      # Clean-room functional specification
├── CONTEXT.md                   # AI agent workspace & toolchain guide
├── BUGS.md                      # Resolved bug log & root-cause notes
├── FUTURE_FEATURES.md           # Planned enhancements
└── LICENSE                      # MIT License
```

---

## Getting Started (Build from Source)

### Prerequisites
* **Flutter SDK** (`3.x` stable, Dart SDK `^3.14.3`)
* **Android SDK** with **API 29+** (`minSdk = 29`)
* **Java 17+** (JDK 17 or 21)

### Setup & Verification

Because generated Android caches, `pubspec.lock`, and build outputs are gitignored to keep the repository minimal, regenerate any missing local scaffold and dependencies after cloning:

```bash
cd my-dock-app
flutter create --platforms=android .
flutter pub get
flutter analyze
flutter test
```

> `flutter create --platforms=android .` only creates missing Android template files and preserves the existing `MainActivity.kt`, `MediaListenerService.kt`, `AndroidManifest.xml`, and `build.gradle.kts`.

### Build APK

**Option A — Interactive Windows Script:**
Run `build-dock-waala.bat` from the repository root and choose `[1]` for Debug APK or `[2]` for Release APK.

**Option B — Flutter CLI:**
```bash
cd my-dock-app

# Debug APK
flutter build apk --debug

# Release APK (signed with debug keys by default in build.gradle.kts; configure release signing for distribution)
flutter build apk --release
```

> **Windows Note:** `my-dock-app/android/gradle.properties` sets `kotlin.incremental=false` to avoid Kotlin incremental cache file-lock issues on Windows.

---

## Documentation & License

* [`SPEC.md`](SPEC.md) — Clean-room functional specification and local persistence schema
* [`CONTEXT.md`](CONTEXT.md) — Workspace map, toolchain setup, and phased version history
* [`BUGS.md`](BUGS.md) — Resolved bug notes
* [`FUTURE_FEATURES.md`](FUTURE_FEATURES.md) — Upcoming feature backlog
* Licensed under the [MIT License](LICENSE)
