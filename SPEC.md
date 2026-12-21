# Clean-Room Functional Specification (`SPEC.md`)

**Target Stack:** Flutter (Android 10+ / API 29+)  
**Current Version:** `0.4.3.1` (`pubspec.yaml`: `0.4.6+16`)  
**Reference Studied:** Focus Dock (`com.rishukumarcodes.Standbyclock`, v5.2.5)

> **Clean-Room Policy:** This specification documents the *functional mechanics* observed in the decompiled reference APK (`decompiled/`). Zero proprietary code, branding, fonts, images, ads, analytics, or billing SDKs are carried over.

---

## 1. Reference Architecture vs. Clean-Room Scope

| Aspect | Reference App (Focus Dock) | Clean-Room Build (`my-dock-app/`) |
| :--- | :--- | :--- |
| **Framework** | Expo / React Native (Hermes `index.android.bundle`) + custom native Kotlin modules | **Flutter** (Dart) + minimal Android platform channel / `MainActivity` config |
| **Monetization & Telemetry** | Firebase Analytics, Firestore, Google Play Billing / OpenIAP, AdServices | **None** (100% offline-first core; zero ads, zero trackers) |
| **Auto-Launch on Charge** | `StandbyDetectorService` (`FOREGROUND_SERVICE_SPECIAL_USE`, `SYSTEM_ALERT_WINDOW`) | **Omitted by user choice** (manual launch / optional Quick Settings Tile later) |
| **Display & Orientation** | Landscape lock (`MainActivity`), `FLAG_KEEP_SCREEN_ON`, `showWhenLocked`, `turnScreenOn` | **Included** (AMOLED true-black `#000000`, sticky immersive landscape, wake lock) |
| **Burn-In Protection** | Periodic OLED pixel-shift toggle | **Included & Mandatory** (true-black canvas + periodic subtle pixel shift) |
| **Persistence** | `RNCAsyncStorage` (JSON-serialized settings & Pomodoro state) | **Included** (`shared_preferences` / local JSON offline storage) |

---

## 2. Android Window, Orientation & Permissions

### 2.1 Window & Immersive Mode (Observed in `MainActivity.java`)
1. **Landscape Orientation Lock:** Reference uses `setRequestedOrientation(6)` (`SCREEN_ORIENTATION_SENSOR_LANDSCAPE`), which locks the app to landscape while allowing 180° flip depending on how the phone sits on a desk stand.
   * *Flutter Equivalent:* `SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight])`.
2. **Keep Screen Awake:** Reference adds `WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON` (`128`) on `onCreate` / `onStart` / `onResume` and `android.permission.WAKE_LOCK` in `AndroidManifest.xml`.
   * *Flutter Equivalent:* `wakelock_plus` (`WakelockPlus.enable()`) + `FLAG_KEEP_SCREEN_ON`.
3. **Immersive Fullscreen:** Hide status bar and navigation bar using sticky immersive mode (`SystemUiMode.immersiveSticky`).
4. **Lock-Screen Visibility (Optional):** `setShowWhenLocked(true)` and `setTurnScreenOn(true)` in `MainActivity.kt` (API 27+) so the dock can remain visible without unlocking if desired.

### 2.2 Android Permissions (Minimal & Opt-In)
* **Always Declared (Zero invasive permissions):**
  * `android.permission.WAKE_LOCK` (keep screen awake while docked)
  * `android.permission.INTERNET` (used **only** when the user enables the opt-in Weather widget)
* **Explicit Opt-In System Access:**
  * `android.permission.BIND_NOTIFICATION_LISTENER_SERVICE` (`MediaListenerService.kt`) — granted manually by the user in Android Notification Access settings, used solely to read active `MediaSessionManager` playback state and send transport controls.
  * *No location permission (`ACCESS_COARSE_LOCATION` / `ACCESS_FINE_LOCATION`) is requested* — weather resolves coordinates from a user-configured city name via Open-Meteo Geocoding.

---

## 3. Core Mechanics

### 3.1 OLED Burn-In Protection (Mandatory)
* **True-Black Canvas:** Background must be pure `#000000` (0% pixel emission on AMOLED/OLED panels). Avoid large solid filled boxes; prefer thin outlines (`1px`–`1.5px`) and high-contrast typography.
* **Periodic Pixel Shift (`OledBurnInGuard`):**
  * Wrap the entire standby clock/widget stage in an animated offset container.
  * Every `N` seconds (default **60 seconds**, configurable), compute a subtle bounded `(dx, dy)` offset within `[-12dp, +12dp]` so pixels never stay static on the same subpixel row/column.
  * Animate the shift smoothly (`1000ms`–`1500ms` `Curves.easeInOut`) so it is imperceptible to the eye while protecting the AMOLED panel.
* **Subtle Burn-In Grid (`OledBurnInGrid`):** Optional true-black **1-physical-pixel** micro-grid overlay spaced every **4 physical pixels** (scaled by `devicePixelRatio`, `oled_grid_enabled`, default `true`), rendered via a cached `ui.ImageShader` tile (`TileMode.repeated`) and flipping phase by 2px every 60 seconds.
* **Night/Dim Mode:** Global opacity slider (`dimOpacity` clamped to `0.25–1.0`) in `SettingsSheet` to lower text/accent brightness in dark rooms.

### 3.2 Clock & Date Engine
* **Update Tick (`ClockTickScheduler`):** Minute-aligned when `showSeconds` is OFF (producing zero frames for ~59.9s so LTPO/AMOLED displays can idle cleanly) and second-aligned when `showSeconds` is ON.
* **Scaling:** All 11 clock faces and `PomodoroRing` use `FittedBox(BoxFit.contain)` inside `FractionallySizedBox(widthFactor: 0.90, heightFactor: 0.90)` at idle, smoothly animating via `AnimatedScale` (`240ms`, `Cubic(0.23, 1.0, 0.32, 1.0)`) to `0.72` while the tap-to-reveal toolbar is shown.
* **Adaptive Refresh Rate (`DisplayModeController`):** Requests max supported Hz (`"high"`) on touch/interaction for 3 seconds, then returns control to Android OS (`"auto"`, `preferredDisplayModeId = 0`).
* **Supported Formats:** 12-hour (with optional AM/PM) and 24-hour toggle, optional seconds display, and date string (`EEE, MMM d` or customizable).
* **Clock Faces (`ClockFaceRegistry` — 13 AMOLED Faces):**
  1. **Minimal Digital** (`MinimalDigitalClock`)
  2. **Retro Flip** (`FlipClock`)
  3. **Bold Condensed** (`BoldCondensedClock` — `BebasNeue`)
  4. **Retro Pixel** (`PixelMatrixClock` — `Silkscreen`)
  5. **Analog Dial** (`AnalogDialClock` — `CustomPainter`)
  6. **Material 3** (`MaterialExpressiveClock`)
  7. **Liquid Glass** (`LiquidGlassClock`)
  8. **Year in Pixels** (`YearInPixelsClock` — 365/366-dot matrix + Year/Month rings)
  9. **Roman Analog** (`RomanAnalogClock` — `XII/III/VI/IX`, Crimson second hand, Roman year)
  10. **Tilted Bold** (`TiltedBoldClock` — overlapping rotated numerals)
  11. **Sun & Weather** (`WeatherDashboardFace` — Moon phase + Sunrise/Sunset arc + Open-Meteo metrics)
  12. **HUD Clock** (`PerformanceStatsFace` — Design 4 HUD: centered hero clock + 4 symbol-driven quadrants for Battery, Net Up/Down, RAM bar, Storage ring + bottom FPS/FT)
  13. **Pac-Man** (`PacManClock` — fixed `#1E3AFF` blue ghost-free maze BG, red/orange marquee pill, `Crackman` time & date in pellet `#FFB897`, top-to-bottom screen-space Pac-Man chomp on minute/hour transitions)
### 3.3 Battery & Charging Indicator
* **Data Source:** `battery_plus` listening to battery level (`0–100%`) and charging state (`charging`, `full`, `discharging`).
* **UI:** Compact, low-footprint indicator pill (icon + percentage + charging bolt when plugged in) that shifts along with the burn-in wrapper.

### 3.4 Pomodoro Focus Timer (Phase 2)
Observed in the reference app's Pomodoro state/settings strings:
* **Phases:** `work` (default 25 min), `shortBreak` (default 5 min), `longBreak` (default 15 min), plus `targetPomodorosPerDay` (default 4–8).
* **State Machine:** `idle` → `running` ↔ `paused` → `completed` (auto-advances or prompts next phase; increments daily completed count).
* **UI:** Circular progress ring (drawn with `CustomPainter` for crisp 60fps rendering on `#000000`) + remaining `MM:SS` + play/pause/skip/reset controls.

### 3.5 Media Controls & Weather (Phase 3)
* **Media Playback Controls (Observed in `MediaPlaybackManager.java`):**
  * Uses a `NotificationListenerService` + `MediaSessionManager.getActiveSessions(componentName)` to detect the active media player (`PlaybackState.STATE_PLAYING == 3`), extract `MediaMetadata` (title, artist, album art), and send transport commands (`play`, `pause`, `skipToNext`, `skipToPrevious`, `seekTo`).
  * Debounces rapid state events (~`150ms`).
* **Weather Widget (`WeatherService` + `WeatherWidgetCard`):**
  * Opt-in (`weather_enabled`, default `false`). Resolves user-configured city name (`weather_city`, default `'New Delhi'`) via Open-Meteo Geocoding (`https://geocoding-api.open-meteo.com/v1/search`) and fetches current temperature & weather code from Open-Meteo Forecast (`https://api.open-meteo.com/v1/forecast`), requiring no API key and no location permission.

---

## 4. Navigation & Gestures

* **Primary Screen (Standby Stage):** Full-screen landscape `#000000` canvas.
* **Gestures:**
  * **Horizontal Swipe (`PageView`):** Switch between clock faces / layouts (Phase 2: Ultra-Minimal ↔ Flip Clock ↔ Pomodoro; Phase 3: StandBy Split-Screen Widgets).
  * **Tap / Long-Press:** Briefly reveal minimal overlay toolbar (Settings gear, Lock/Dim toggle) that auto-hides after 4 seconds of inactivity to keep the desk view distraction-free.
* **Settings Sheet/Screen:** Modal dark sheet for:
  * 12h / 24h format, show seconds
  * Accent color preset (Pure White, Warm Amber, Cyan, Emerald, Crimson)
  * Burn-in shift interval & amplitude
  * Pomodoro durations (Work / Short Break / Long Break / Daily Target)

---

## 5. Local Persistence Schema (Offline-Only)

Stored locally via `shared_preferences` (`DockPreferences`):
* `clock_is_24h` (`bool`, default `false`)
* `clock_show_seconds` (`bool`, default `false`)
* `clock_face_index` (`int`, default `0`)
* `theme_accent_name` (`string`, default `'Pure White'`)
* `oled_shift_enabled` (`bool`, default `true`)
* `oled_shift_interval_sec` (`int`, default `60`)
* `oled_grid_enabled` (`bool`, default `true`)
* `oled_dim_opacity` (`double`, default `1.0`)
* `pomo_work_min` (`int`, default `25`)
* `pomo_short_break_min` (`int`, default `5`)
* `pomo_long_break_min` (`int`, default `15`)
* `pomo_daily_target` (`int`, default `6`)
* `pomo_completed_today` (`int`, default `0`)
* `pomo_last_date` (`string`, ISO date `YYYY-MM-DD`)
* `weather_enabled` (`bool`, default `false`)
* `weather_city` (`string`, default `'New Delhi'`)

---

## 6. Implementation Status (`my-dock-app/`)

All 6 planned phases are implemented:
1. **Phase 1:** Flutter project scaffold, immersive landscape + `wakelock_plus`, true-black `#000000` canvas, `OledBurnInGuard`, `MinimalDigitalClock`, and `BatteryPill`.
2. **Phase 2:** Offline `DockPreferences` (`shared_preferences`), tap-to-reveal auto-hiding toolbar, AMOLED accent presets, and modal `SettingsSheet`.
3. **Phase 3:** Horizontal `PageView` clock face switcher, bundled OFL `.ttf` fonts, and 3D `FlipClock`.
4. **Phase 4:** `ClockFaceRegistry` with 7 total AMOLED-safe clock faces (`MinimalDigitalClock`, `FlipClock`, `BoldCondensedClock`, `PixelMatrixClock`, `AnalogDialClock`, `MaterialExpressiveClock`, `LiquidGlassClock`).
5. **Phase 5:** Pomodoro focus timer (`PomodoroController` state machine, `PomodoroRing` `CustomPainter`, daily rollover, and duration settings).
6. **Phase 6:** `StandBySplitScreen` 2-column widget stage, `OledBurnInGrid`, opt-in Android `MediaSessionManager` playback controls (`MainActivity.kt` + `MediaListenerService.kt`), and opt-in Open-Meteo `WeatherService` & `WeatherWidgetCard`.
