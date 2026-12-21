# Dock Waala

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029%2B)-3DDC84?logo=android&logoColor=white)](https://developer.android.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A clean, ad-free, offline-first **AMOLED desk standby clock** for **Android 10+ (API 29+)** built with Flutter.

Designed for phones sitting on a desk stand or nightstand, **Dock Waala** renders on a true `#000000` black canvas with mandatory OLED burn-in protection, swipeable clock faces, a built-in Pomodoro focus timer, and an Apple StandBy-inspired split-screen widget view — with **zero ads, zero analytics, and zero background trackers**.

---

## Features

### 13 AMOLED-Safe Clock Faces & Custom Home Pages
Arrange your standby pages Android-launcher-style (`HomePagesEditor` with `Wrap` grid, 6-dot drag reordering, and live mini-preview picker) across 13 clock faces plus Pomodoro & StandBy Split-Screen:
1. **Minimal Digital** — Clean monospace clock (`JetBrainsMono`) with date
2. **Retro Flip** — 3D split-flap flip clock animation
3. **Bold Condensed** — Stacked editorial poster display (`BebasNeue`)
4. **Retro Pixel** — Crisp `5×7` LED pixel-matrix clock (`Silkscreen`)
5. **Analog Dial** — Custom-painted minimalist analog watch face
6. **Material 3** — Burn-in-safe outlined stadium & squircle clock
7. **Liquid Glass** — Specular-rimmed translucent standby face
8. **Year in Pixels** — 365/366-day progress dot grid with year & month rings
9. **Roman Analog** — Classic dial with Roman numerals & Roman year
10. **Tilted Bold** — Kinetic `±0.10 rad` tilted dual-layer display
11. **Weather Dashboard** — Moon phase, sunrise/sunset arc & extended weather
12. **HUD Clock** — Spaceship-style live battery, net speed, RAM, storage & FPS telemetry
13. **Pac-Man** — Classic arcade marquee pill with animated Pac-Man chomp transitions

### OLED Burn-In Protection
* **True-Black `#000000` Canvas:** OLED subpixels remain completely off for background areas.
* **Periodic Pixel Shift (`OledBurnInGuard`):** Smoothly shifts the entire stage within a bounded `±12dp` range on a configurable interval (default `60s`).
* **Subtle Burn-In Grid (`OledBurnInGrid`):** Optional ultra-faint pixel grid overlay.
* **Night Dimming & Accents:** Adjustable dim opacity (`25%–100%`) and categorized AMOLED palettes (*Soft*, *Pastels*, *Saturated*, *Neon*, plus *Randomise* & *Refresh daily*) with per-face overrides in `CustomizationStudio`.

### Pomodoro Focus Timer
* Dedicated full-screen **Pomodoro Ring** (`CustomPainter`) with `Work`, `Short Break`, and `Long Break` phases.
* Configurable durations, daily target, and automatic daily session count rollover stored offline.

### StandBy Split-Screen
* Two-column landscape dashboard pairing the **Minimal Digital** clock with live **Media Controls**, **Weather**, and **Pomodoro** status cards.

### Distraction-Free Controls
* Sticky immersive landscape mode (`sensorLandscape`), `WAKE_LOCK` (`FLAG_KEEP_SCREEN_ON`), and lock-screen visibility (`showWhenLocked` / `turnScreenOn`).
* Tap anywhere to briefly reveal the auto-hiding toolbar (4-second timeout) for quick access to the modal **Settings Sheet**.
* Live **Battery Pill** with percentage and charging indicator.

---

## Privacy & Permissions

Dock Waala is **offline-first** and intentionally omits background auto-launch-on-charge services (`ACTION_POWER_CONNECTED` / overlay services).

| Permission / Access | Purpose | Required? |
| :--- | :--- | :--- |
| `WAKE_LOCK` | Keeps the screen awake while docked | Always (Core) |
| `INTERNET` | Fetches weather from Open-Meteo **only** when Weather is enabled | Opt-in feature |
| `BIND_NOTIFICATION_LISTENER_SERVICE` | Reads active `MediaSessionManager` playback state & sends play/pause/next/prev commands | Opt-in (User grants manually in Android Settings) |
| Location (`ACCESS_*_LOCATION`) | **Not requested** — Weather resolves coordinates from your chosen city name via Open-Meteo Geocoding | Never requested |

---

## Project Structure

```text
Dock_Waala/
├── my-dock-app/                 # Flutter application (com.dockwaala.dock_waala)
│   ├── android/                 # minSdk 29, MainActivity.kt (MethodChannel + window flags), MediaListenerService.kt
│   ├── assets/fonts/            # Bundled OFL fonts (JetBrainsMono, BebasNeue, Silkscreen)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── core/                # DockPreferences (shared_preferences), AmoledTheme, OledBurnInGuard, OledBurnInGrid
│   │   └── features/            # battery, clock (7 faces + registry), media, pomodoro, settings, standby, weather
│   ├── test/                    # Unit & widget tests (12 test suites)
│   └── pubspec.yaml
├── SPEC.md                      # Clean-room functional specification
├── CONTEXT.md                   # AI agent workspace & toolchain guide
└── LICENSE                      # MIT License
```

---

## Getting Started (Build from Source)

### Prerequisites
* **Flutter SDK** (3.x stable)
* **Android SDK** with **API 29+** (`minSdk = 29`)
* **Java 17+** (JDK 17 or 21)

### Setup & Verification

Because generated Android boilerplate (`res/`, `debug/`, `profile/`, `gradle/`), `pubspec.lock`, and build caches are gitignored to keep the repository minimal, regenerate the local platform scaffold and dependencies after cloning:

```bash
cd my-dock-app
flutter create --platforms=android .
flutter pub get
flutter analyze
flutter test
```

> `flutter create --platforms=android .` only creates missing Android template files (`res/`, `gradle/`, `debug/`, `profile/`) and preserves the existing `MainActivity.kt`, `MediaListenerService.kt`, `AndroidManifest.xml`, and `build.gradle.kts`.

### Build APK

```bash
# Debug APK
flutter build apk --debug

# Release APK (signed with debug keys by default in build.gradle.kts; configure release signing for distribution)
flutter build apk --release
```

> **Windows Note:** `my-dock-app/android/gradle.properties` sets `kotlin.incremental=false` to avoid Kotlin incremental cache file-lock issues on Windows.

---

## Documentation & License

* See [`SPEC.md`](SPEC.md) for the clean-room functional specification and local persistence schema.
* Licensed under the [MIT License](LICENSE).
