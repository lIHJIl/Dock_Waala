# Project Context for AI Agents (`CONTEXT.md`)

This file gives AI coding agents instant awareness of the **Dock Waala** workspace structure, clean-room constraints, local toolchain paths, build quirks, and phased development status.

---

## 1. Project Overview & Clean-Room Rules
* **App Name:** **Dock Waala** (`com.dockwaala.dock_waala`)
* **Goal:** Clean, ad-free, offline-first AMOLED desk standby clock for **Android 10+ (API 29+)** built in **Flutter**.
* **Clean-Room Policy:** `Input/` and `decompiled/` are strictly for studying *functional mechanics* of the reference app (`com.rishukumarcodes.Standbyclock`). **Never** copy proprietary code, branding, fonts, images, ads, analytics, or billing SDKs into `my-dock-app/`.
* **Scope Constraints:**
  * **AMOLED-Only:** True `#000000` background + mandatory periodic pixel-shift burn-in protection.
  * **No Auto-Launch on Charge:** Omitted by user decision (no `ACTION_POWER_CONNECTED` background receivers or foreground services).
  * **Offline-First & Opt-In Permissions:** `INTERNET` is used only by the opt-in weather feature; notification access (`BIND_NOTIFICATION_LISTENER_SERVICE`) is strictly opt-in, granted manually by the user in system settings, and used only to read active media session playback controls (never reading personal notifications). Open-source OFL `.ttf` fonts are bundled locally in `my-dock-app/assets/fonts/`.

---

## 2. Workspace Structure

```text
Dock_Waala/
├── .gitignore                   # Ignores Input/, decompiled/, build/, .gradle/, *.apk, IDE files
├── build-dock-waala.bat         # One-click Windows APK builder (Debug/Release)
├── Input/Focus_dock_bundle/     # Reference APK & splits (gitignored, read-only)
├── decompiled/                  # Gitignored apktool/jadx outputs
├── LICENSE                      # MIT License
├── README.md                    # GitHub project overview, features, permissions & build guide
├── SPEC.md                      # Clean-room functional specification
├── CONTEXT.md                   # This file (AI agent workspace guide)
└── my-dock-app/                 # Clean-room Flutter implementation
    ├── android/                 # minSdk=29, MainActivity.kt (com.dockwaala/media + Window flags), MediaListenerService.kt
    ├── assets/fonts/            # Bundled OFL .ttf fonts (JetBrainsMono, BebasNeue, Silkscreen, SpaceGrotesk, Fraunces)
    ├── lib/
    │   ├── main.dart            # App entry -> StandbyScreen
    │   ├── core/                # display/, storage/dock_preferences.dart, theme/amoled_theme.dart, widgets/ (OledBurnInGuard & OledBurnInGrid)
    │   └── features/            # battery/, clock/ (ClockFaceRegistry, ClockTickScheduler + 12 clock faces), media/, pomodoro/, settings/, standby/, stats/ (PerformanceStatsFace), weather/
    ├── test/                    # Unit & widget tests (28 test suites, 54 tests)
    └── pubspec.yaml             # material_ui, wakelock_plus, battery_plus, intl, shared_preferences, http
```

---

## 3. Local Toolchain & Environment (Windows)
If a fresh shell session does not have these on `PATH`, prepend them explicitly:
* **Flutter SDK (`3.50.3`, `stable`):** `C:\src\flutter\bin`
* **Git for Windows:** `C:\Program Files\Git\cmd`
* **Java (JDK 21):** `C:\Program Files\Eclipse Adoptium\jdk-21.0.13.10002-hotspot\`
* **Android SDK (`ANDROID_HOME`):** `%LOCALAPPDATA%\Android\Sdk`
  * Installed: `cmdline-tools;latest`, `platform-tools`, `platforms;android-35`, `platforms;android-36`, `build-tools;35.0.0`, `build-tools;36.0.0`, `build-tools;28.0.3`, `ndk;28.2.13676358`.
* **Reverse-Engineering Tools (for reference inspection only):**
  * `apktool`: `<local-tools-dir>\ApkTool\apktool.bat` (or on `PATH`)
  * `jadx`: `<local-tools-dir>\jadx\app\jadx-gui-1.5.7-all.jar` (`jadx.cli.JadxCLI`, or `jadx` on `PATH`)

---

## 4. Known Gotchas & Conventions
1. **`material_ui` Import (Flutter 3.50.3):** `package:flutter/material.dart` is deprecated in Flutter 3.47+ and triggers analyzer infos. Always import `package:material_ui/material_ui.dart` in `lib/` and `test/`.
2. **Windows Kotlin Incremental Cache Lock:** `my-dock-app/android/gradle.properties` includes `kotlin.incremental=false` to prevent `Could not close incremental caches ... .tab` failures on Windows. Do not remove it.
3. **PowerShell `sdkmanager` Semicolons:** If invoking `sdkmanager.bat` from PowerShell, wrap it in `cmd /c` so package IDs containing `;` (e.g., `"platforms;android-36"`) are not split.
4. **Adaptive Refresh & Idle Ticking:** Clock faces use `ClockTickScheduler` (minute-aligned when `showSeconds == false` so LTPO/AMOLED screens settle cleanly with zero redraws for ~59.9s). `DisplayModeController` boosts to `'high'` on touch for 3s and returns to `'auto'` (`preferredDisplayModeId = 0`).
5. **Debug Builds by Default:** Run `flutter build apk --debug` during iteration unless a release build is explicitly requested.
6. **Version Naming (`ver x.y.z`):** `x` = major release, `y` = feature chapter (`4` = UI_FIX & Polish), `z` = completed phase (`3.2`). Current display version: **`0.4.3.2`** (`pubspec.yaml` uses numeric SemVer `0.4.7+17` for Gradle compatibility). Update after every phase.
7. **Visual Design Preview First:** For any new clock face, theme, or UI design, always render an inline HTML visual preview (`generative_ui` / `<agent-embed>`) and iterate on it until the user is satisfied before writing Flutter code.
8. **Feature-Focused Multi-Phased Versions:** From Chapter 3 onward, each version focuses on a single feature, implemented across multiple small phases (Design Preview → Core/Data → UI/Motion → Polish & Tests) for quality.

---

## 5. Verification Commands
Run from `my-dock-app/` with `ANDROID_HOME` and Flutter/Git on `PATH`:
```powershell
flutter analyze
flutter test
flutter build apk --debug
```

---

## 6. Phased Roadmap Status
* **Phase 1 (Complete):** Core shell, immersive landscape, `WAKE_LOCK`, `#000000` canvas, `OledBurnInGuard`, `MinimalDigitalClock`, `BatteryPill`.
* **Phase 2 (Complete):** Offline `shared_preferences` persistence (`DockPreferences`) + tap-to-reveal auto-hiding toolbar + modal AMOLED `SettingsSheet`.
* **Phase 3 (Complete):** Horizontal `PageView` clock face switcher + bundled OFL `.ttf` fonts + 3D Retro Flip Clock (`FlipClock`).
* **Phase 4 (Complete):** `ClockFaceRegistry` + 5 new AMOLED-safe faces (`BoldCondensedClock`, `PixelMatrixClock`, `AnalogDialClock`, `MaterialExpressiveClock`, `LiquidGlassClock`).
* **Phase 5 (Complete):** Pomodoro focus timer (`PomodoroController` state machine + `PomodoroRing` `CustomPainter` + daily session rollover + `SettingsSheet` focus duration).
* **Phase 6 (Complete):** `StandBySplitScreen` 2-column widget stage (9 swipeable pages total in `StandbyScreen`: 7 clock faces + Pomodoro + Split-Screen), `OledBurnInGrid`, opt-in `MediaSessionManager` media controls (`MediaListenerService.kt`), and opt-in Open-Meteo `WeatherService` & `WeatherWidgetCard` (city-name geocoding, no location permission).
* **v0.4.3.x — Standby Split-Screen, A11y & Bug Fixes (`0.4.3.2`):**
  * **Phase 0.4.3.1 (Complete):** Upgraded `StandBySplitScreen` (`55:45` + divider + `scaleDown` guard + `48dp` Pomodoro button), `WeatherWidgetCard` (tap-to-open-settings & tap-to-retry), `MediaWidgetCard` (rounded ripple + null-media button guard), `PomodoroRing` (`LayoutBuilder` sizing with `>=48dp` buttons), and `BatteryPill` (theme-aware charging tint).
  * **Phase 0.4.3.2 (Complete):** Raised `AmoledTheme.subtleText` alpha to `(0.82 * _clampedDim).clamp(0.22, 0.82)` (`5.54:1` over `#000000`, WCAG AA), aligned `_clampedDim = dimOpacity.clamp(0.25, 1.0)`, added unified `Semantics` (`liveRegion: false`) to `BatteryPill`, `PomodoroRing`, and `StandBySplitScreen` timer (`v0_4_standby_a11y_test.dart`), and fixed `BUGS.md` (`HomePagesEditor` `Add Page` stale `settings` closure + `Wrap` vertical scroll with `Draggable`/`DragTarget` reordering & `Page X / Y` indicator in `v0_4_bugs_fix_test.dart`).
* **v0.4.2.x — Clock Face Differentiation (`0.4.2.2`):**
  * **Phase 0.4.2.1 (Complete):** Added `clampedDim` & `fittedAlignment` on `AmoledTheme`; redesigned `BoldCondensedClock` (stacked `HH`/`MM` editorial poster + vertical date/seconds rail), `PixelMatrixClock` (`5×7` LED `CustomPainter` + dim-scaled unlit sockets + `:SS` badge), and `TiltedBoldClock` (`±0.10 rad` kinetic tilt + dual-layer stroked `MM`).
  * **Phase 0.4.2.2 (Complete):** Redesigned `MaterialExpressiveClock` (burn-in-safe `1.5px` outline stadium `HH` + rotated squircle `MM`) and `LiquidGlassClock` (dim-scaled specular rim + floating date pill), plus `v0_4_clock_diff_test.dart`.
* **v0.4.1.x — UI_FIX (`0.4.1.4`):**
  * **Phase 0.4.1.1 (Complete):** Implemented `StudioSurfaceTheme` (`studio_surface_theme.dart`) using controlled `tonalSpot` seeded from opaque `globalTheme.accentColor` (memoized, `dimOpacity`-immune), applied elevated surfaces to `CustomizationStudio`, `HomePagesEditor`, `_FaceGridPickerDialog`, and `StandbyScreen` floating toolbar, added neutral `#121214` swatch well + double-ring selection, and verified WCAG AA contrast in `v0_4_surface_theme_test.dart`.
  * **Phase 0.4.1.2 (Complete):** Built `studio_controls.dart` (`StudioSectionCard`, `StudioToggleRow`, auto-stacking `AnimatedAlign` `StudioSegmentedRow`, `tabularFigures` `StudioSliderCard` with `onChangeEnd` persistence) and refactored all 5 `CustomizationStudio` option tabs (`48dp` targets + full `Semantics`).
  * **Phase 0.4.1.3 (Complete):** Switched `CustomizationStudio` to clamped `34%` (`220–340dp`) preview column + `16:9` recessed `#000000` bezel (`2px` border + `1px` `#1A1A1A` rim), `160ms` `AnimatedSwitcher` face transitions, `48dp` `<` / `>` steppers, and compact-height chip guard (`v0_4_bezel_preview_test.dart`).
  * **Phase 0.4.1.4 (Complete):** Polished `StandbyScreen` floating toolbar (`200ms` `Cubic(0.23,1,0.32,1)` scale + opacity, `48dp` targets + `Semantics`, synced page dots, `StandBySplitScreen` `72%` scale, `#000000` Studio cross-fade route), fixed `HomePagesEditor` scale reversal, and made `_FaceGridPickerDialog` responsive (`2/3` cols, `150ms` dismiss, `v0_4_toolbar_picker_test.dart`).
* **v0.3 — Android-Style Home Pages (`0.3.4`):**
  * **Phase 0.3.1 (Complete):** Added `HomePageRegistry` (`clock_face_registry.dart`) and `homePageIds` persistence (`dock_preferences.dart`) supporting custom page count (`>= 1`), order, and tool pages (`focus_timer`, `standby_split`).
  * **Phase 0.3.2 (Complete):** Built `HomePagesEditor` (`home_pages_editor.dart`) in `CustomizationStudio` (`StudioTab.pages`) with add/remove/reorder page cards, long-press tactile lift, and swipeable 3-column Visual Grid Picker (`_FaceGridPickerDialog`) with static `RepaintBoundary` live mini previews.
  * **Phase 0.3.3 (Complete):** Wired `StandbyScreen` dynamically to `homePageIds` with `PageController` rebuild on page-count changes, 1-page safety guards, and long-press Home shortcut to `StudioTab.pages`.
  * **Phase 0.3.4 (Complete):** Hid redundant left preview pane on `StudioTab.pages` for full-width layout and replaced `<`/`>` arrows with a 6-dot drag handle (`ReorderableListView.builder` + `ReorderableDragStartListener`) for free horizontal drag-to-reorder.
* **Project Reincarnation (`0.2.r5`):**
  * **Phase R1 (Complete):** Fade + scale swipe transitions, scroll-only page dots (auto-hide after `1.5s`), infinite scrolling, and page auto-swipe (`Off` / `30s` / `1m` / `5m`).
  * **Phase R2 (Complete):** Full-screen landscape `CustomizationStudio` with live mini preview + in-studio face switcher (Prev/Next chevrons & face chips), dual-tone `AmoledTheme`, categorized palettes (`Soft`, `Pastels`, `Saturated`, `Neon` + `Randomise` + `Refresh daily`), 5 offline OFL fonts, per-face `FaceOverride` (colors/font/alignment), and `°C / °F` toggle.
  * **Phase R2.1 (Complete):** `RepaintBoundary` caching on `OledBurnInGrid` & `PageView` children + GPU-composited `FadeTransition` for smooth swipe scrolling.
  * **Phase R2.2 (Complete):** `OledBurnInGrid` converted to a cached `4×4` `ui.ImageShader` tile (`TileMode.repeated`), cutting ~1,200 `drawLine` calls down to 1 `drawRect`.
  * **Phase R3 (Complete):** 4 screenshot-inspired faces added to `ClockFaceRegistry` (`11` total): `YearInPixelsClock`, `RomanAnalogClock` (with Roman year), `TiltedBoldClock`, and `WeatherDashboardFace` (Moon Phase + Sunrise/Sunset arc + extended Open-Meteo metrics).
  * **Phase R3.1 (Complete):** `90%` idle clock coverage ↔ `72%` toolbar-visible mode via `240ms` GPU `AnimatedScale` (`Cubic(0.23, 1.0, 0.32, 1.0)`) on tap/timeout, plus tighter `YearInPixelsClock` (`620×288`) & `RomanAnalogClock` (`340×250`) bounds.
  * **Phase R4 (Complete):** `PerformanceStatsFace` (`12` total faces in `ClockFaceRegistry`), `com.dockwaala/stats` Android telemetry channel (Net Up/Down speed, RAM, Storage donut, Battery °C/V, live FPS) with 2s active-only polling.
  * **Phase R4.1 (Complete):** Revamped `PerformanceStatsFace` into **Design 4 ("The HUD")** — centered tabular hero clock + 4 low-reflow symbol-driven quadrants (Battery, Net Speed, RAM bar, Storage ring) + bottom `FPS | FT` bar on pure `#000000`.
  * **Phase R5 (Complete):** Added `PacManClock` (`pacman_clock`, `13` total faces in `ClockFaceRegistry`) as a classic arcade marquee pill (`#E50000`/`#FF7A00` double border, `Crackman` font in pellet `#FFB897`, fixed `#1E3AFF` ghost-free blue maze BG) with a `1350ms` top-to-bottom screen-space Pac-Man chomp journey (`120Hz` boost via `onAnimate`, idle between ticks via `ClockTickScheduler`), and renamed `'Perf Stats'` to `'HUD Clock'`.
