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
    ├── assets/fonts/            # Bundled OFL .ttf fonts (JetBrainsMono, BebasNeue, Silkscreen)
    ├── lib/
    │   ├── main.dart            # App entry -> StandbyScreen
    │   ├── core/                # display/, storage/dock_preferences.dart, theme/amoled_theme.dart, widgets/ (OledBurnInGuard & OledBurnInGrid)
    │   └── features/            # battery/, clock/ (ClockFaceRegistry, ClockTickScheduler + 7 faces), media/, pomodoro/, settings/, standby/, weather/
    ├── test/                    # Unit & widget tests (14 test suites, 17 tests)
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
