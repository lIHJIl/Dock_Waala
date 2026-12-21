# Dock Waala — Remaining UI Fixes (`v0.4.3.x`)

> **Core Principle:** Pure `#000000` AMOLED burn-in safety applies to **Standby clock faces**, **NOT** the app's own configuration UI. *(App Chrome `0.4.1.x` and Clock Face Differentiation `0.4.2.x` are complete.)*

---

## 1. Standby Split-Screen, Pomodoro & Battery (`standby_split_screen.dart`, `pomodoro_ring.dart`, `battery_pill.dart`, `weather_widget_card.dart`)
* **Problems:**
  1. **Equal `5:5` Split & Card Monotony (`standby_split_screen.dart`):** `MinimalDigitalClock` floats in excess left space while right-column cards (`MediaWidgetCard`, `WeatherWidgetCard`, Pomodoro row) share identical `#0A0A0A` containers with `12–14px` text (too small at 2–3 ft desk distance). Disabled `"Weather Off"` wastes space with no tap action, and `"Tap to retry"` has no `onTap` handler.
  2. **`PomodoroRing` `FittedBox` Shrinking (`pomodoro_ring.dart`):** Hardcoded `240×240` ring + `36px` gap inside `FittedBox` shrinks `START/PAUSE` and `Reset/Skip` buttons below `48×48dp` on compact screens.
  3. **`BatteryPill` Hardcoded Green (`battery_pill.dart`):** Uses `Color(0xFF00E676)` when charging regardless of user's `AmoledTheme` (breaks warm amber/red night themes).
* **Proposed Solutions:**
  * **Split-Screen Layout:** Switch to `55:45` responsive split with a subtle `1px` vertical `hairlineBorder` divider; enlarge `MediaWidgetCard` title (`16px`) & `WeatherWidgetCard` temp (`22–24px`), and make disabled `"Weather Off"` tap-to-open-Weather-settings (and wire `"Tap to retry"` to `_refresh()`).
  * **Responsive `PomodoroRing`:** Replace outer `FittedBox` with `LayoutBuilder` (`ringSize = min(maxHeight * 0.8, 240.0)`) so `START/PAUSE` and `Reset/Skip` stay `>= 48dp`.
  * **Theme-Aware `BatteryPill`:** Use `theme.effectivePrimary` (or theme-harmonized tint) instead of hardcoded `#00E676`.

---

## 2. Standby Accessibility & Contrast Floors (`amoled_theme.dart` + Standby Widgets)
* **Problems:**
  1. **`subtleText` Contrast Floor (`amoled_theme.dart`):** `#A0A0A0` at `0.72` alpha (`~#737373`) is borderline `< 4.5:1` for `11–13px` labels.
  2. **Missing `Semantics`:** `BatteryPill`, `PomodoroRing`, and `StandBySplitScreen` timer lack unified semantic labels (`MergeSemantics` + `ExcludeSemantics` on decorative icons).
* **Proposed Solutions:**
  * Raise `subtleText` floor (`>= 0.78` alpha at `dimOpacity == 1.0`).
  * Add `MergeSemantics` + full `Semantics` labels on `BatteryPill`, `PomodoroRing`, and `StandBySplitScreen` timer (`>= 48dp` hit targets on all buttons).
