# Dock Waala — App UI Audit & Revamp Spec (`v0.4`)

> **Core Principle:** Pure `#000000` AMOLED burn-in safety applies to **Standby clock faces**, **NOT** the app's own configuration and navigation UI (`CustomizationStudio`, `HomePagesEditor`, `_FaceGridPickerDialog`, and floating overlays).

---

## 1. Identified UI Problems

### 1.1 Flat `#000000` Void (Zero Surface Hierarchy)
* **Where:** `customization_studio.dart`, `home_pages_editor.dart`, `_FaceGridPickerDialog`, `standby_screen.dart` floating toolbar.
* **Problem:** All chrome, rails, option rows, and modal dialogs use `#000000` / `#070707` backgrounds with `1px` low-alpha white borders (`white @ 0.12`). Without tonal surface layers, cards, navigation rail, and active controls blur together.
* **Fix:** Introduce a 3-tier elevated dark surface system (canvas → elevated surface card → interactive pill/bezel), keeping `#000000` strictly inside the recessed **Live Clock Preview** bezel so users still see true AMOLED contrast.

### 1.2 Raw Stock Controls & Missing Visual Hierarchy
* **Where:** `Display`, `Color`, `Face`, `Weather`, and `System` tabs in `customization_studio.dart`.
* **Problem:** Options are stacked as ungrouped `SwitchListTile`, `ChoiceChip`, and `Slider` widgets with no section cards, no helper subtitles, and no visual rhythm.
* **Fix:** Group related settings into elevated rounded cards with clear titles, concise helper subtitles, custom segmented pills (e.g., `12h / 24h`, `Left / Center / Right`, `°C / °F`), and refined sliders/switches.

### 1.3 Cramped Options Column (Preview Width Imbalance)
* **Where:** `customization_studio.dart` (`flex: 4` preview vs `flex: 5` options).
* **Problem:** The preview pane consumes `44%` of landscape width on every tab, cramping palette swatches, sliders, and toggles on the right.
* **Fix:** Slim the preview column to `~35%` (`flex: 7` vs `flex: 13` or fixed proportional width) and frame it like a recessed hardware/AMOLED screen bezel (while keeping `StudioTab.pages` full-width).

### 1.4 Unpolished Floating Toolbar (`StandbyScreen`)
* **Where:** `standby_screen.dart` top-right toolbar pill.
* **Problem:** Plain `#0A0A0A` pill with bare `IconButton`s and weak active-state contrast.
* **Fix:** Upgrade to an elevated translucent/frosted surface pill with active-tab highlight pills, crisp spacing, and tactile press feedback.

---

## 2. Complete Revamp Scope (`v0.4`)

1. **`CustomizationStudio` (`customization_studio.dart`):**
   * New elevated surface palette + active rail indicator pill + version footer.
   * Grouped setting cards with helper subtitles and custom segmented controls.
   * Slimmer (`~35%`) recessed `#000000` Live Preview bezel.
2. **`HomePagesEditor` & `_FaceGridPickerDialog` (`home_pages_editor.dart`):**
   * Richer elevated page cards, clearer drag-handle & remove affordance, and polished picker dialog header/grid spacing.
3. **Standby Floating Toolbar (`standby_screen.dart`):**
   * Elevated translucent pill with clear active-state indicators.
4. **Clock Faces Differentiation (v0.4 Part 2):**
   * Audit and upgrade lookalike clock faces (`Minimal Digital`, `Bold Condensed`, `Pixel Matrix`, `Tilted Bold`, `Material Expressive`, `Liquid Glass`) so every face has a distinct visual identity.

---

## 3. Proposed Solutions (Hardened by 4-Judge Audit for v0.4)

### 3.1 Dynamic Accent-Tinted Dark Surface System (`StudioSurfaceTheme`)
* **Memoized Token Generator:** Derive an elevated dark Material 3 `ColorScheme` using `DynamicSchemeVariant.tonalSpot` seeded from **opaque `globalTheme.accentColor`** (`withValues(alpha: 1.0)`), **never** `effectivePrimary` (so `dimOpacity` never dims Studio UI) and **never** `previewTheme` (so stepping faces doesn't flash chrome). Memoize by `seed.toARGB32() ^ highContrast.hashCode`.
  * **Canvas Background:** `surfaceContainerLowest` (pure `Colors.black` when `MediaQuery.highContrastOf(context)` is true).
  * **Navigation Rail & Secondary Chrome:** `surfaceContainerLow`.
  * **Grouped Setting Cards & Page Cards:** `surfaceContainer` with `1px` `outlineVariant` (`alpha: 0.55`) border.
  * **Segmented Pill Tracks & Nested Controls:** `surfaceContainerHigh`.
  * **Active Tab / Selected Pill Highlight:** **Full-opacity `primaryContainer`** with **`onPrimaryContainer`** foreground + `primary.withValues(alpha: 0.65)` border (guarantees `>= 4.5:1` text and `>= 3:1` UI contrast even for `#FFFFFF` and `#FFEA00` seeds).
* **True AMOLED Preview Isolation & Swatch Neutrality:** Only the **recessed Live Clock Preview bezel** (and mini thumbnails) stays pure `#000000`. Palette swatches on the `Color` tab sit inside a neutral `#121214` well with a double-ring selection indicator (`2px` `#000000` inner gap + `2px` `Colors.white` outer ring).

### 3.2 Grouped Setting Cards & Custom Segmented Controls (`studio_controls.dart`)
* **Reusable UI Primitives (with full `Semantics` & `48×48dp` targets):**
  * `StudioSectionCard`: Optional uppercase eyebrow header (`11.5px`, `w600`, `letterSpacing: 0.8`, `onSurfaceVariant`, `Semantics(header: true)`), `18px` outer radius (`surfaceContainer`), `1px` `outlineVariant` internal dividers.
  * `StudioToggleRow`: Full-row `InkWell` (`minHeight: 48`), `MergeSemantics` + `Semantics(toggled: value)`, `ExcludeSemantics` on `10px`-radius icon badge, bold title + `onSurfaceVariant` subtitle + styled `Switch`.
  * `StudioSegmentedRow<T>`: Auto-stacks (title/subtitle top, full-width track below) when `options.length > 2`; inline only for binary toggles (`12h | 24h`, `°C | °F`). Uses **`AnimatedAlign` + `FractionallySizedBox`** (`180ms`, `Cubic(0.23, 1.0, 0.32, 1.0)`) for zero-layout-pass 120Hz pill sliding, `minHeight: 48` + `Semantics(button: true, selected: isSelected)`.
  * `StudioSliderCard`: Compact `SliderTheme` (`trackHeight: 4`, `overlayRadius: 14`), `FontFeature.tabularFigures()` on the `ExcludeSemantics` value badge, `onChanged` for live UI, `onChangeEnd` for disk persistence, and `RepaintBoundary` around the preview.

### 3.3 Slim 34% Recessed Preview Bezel (`customization_studio.dart`)
* **Responsive Clamped Width:** Replace blind `7:13` flex with `LayoutBuilder`: `previewWidth = (availableWidth * 0.34).clamp(220.0, 340.0)` (keeping `StudioTab.pages` full-width).
* **Recessed Hardware Bezel:** Constrain the `#000000` preview to `AspectRatio(16 / 9)` centered vertically (eliminating tall black dead space), wrapped in `RepaintBoundary` + `Semantics(label: 'Live clock preview: $faceName', readOnly: true, child: ExcludeSemantics(...))`. Use `2px` `outlineVariant` outer bezel + `1px` `#1A1A1A` inner rim (zero `saveLayer` blur).
* **Face Switcher Bar:** `48×48dp` hit-target `<` / `>` buttons with `scale(0.95)` press feedback, `Semantics(liveRegion: true)` on face name, and `AnimatedSwitcher` (`160ms`, `easeOut`) on face change.

### 3.4 Dynamic-Tinted Floating Toolbar & Polished Pages/Picker (`standby_screen.dart`, `home_pages_editor.dart`)
* **Standby Floating Toolbar:** Seeded from global `_settings.toTheme().accentColor` (never per-page theme, preventing swipe color flashes). Uses **opaque `surfaceContainerHigh`** (no `BackdropFilter` blur jank or digit bleed-through; auto-hides so zero burn-in risk), `200ms` `Cubic(0.23, 1.0, 0.32, 1.0)` fade + `ScaleTransition(0.96 → 1.0)` reveal, `48×48dp` touch targets, `primaryContainer` active capsule, and `scale(0.94)` press feedback.
* **`HomePagesEditor` & `_FaceGridPickerDialog`:** Apply `StudioSurfaceTheme` tiers, fix `_PageOverviewCard` `0.96 → 1.03` scale reversal (stay at `0.97` until long-press triggers), set `reverseTransitionDuration: 150ms` on picker dismiss, and make `_FaceGridPickerDialog` responsive (`92% × 90%` when `height < 420`, `width > 680 ? 3 : 2` columns).

---

## 4. v0.4 Multi-Phase Execution Plan *(Completed in `0.4.1.1`–`0.4.1.4`)*
1. **Phase 0.4.1.1 (Complete):** `StudioSurfaceTheme` (`tonalSpot` memoized from opaque `accentColor`, `#121214` swatch well + double-ring).
2. **Phase 0.4.1.2 (Complete):** `studio_controls.dart` (`StudioSectionCard`, `StudioToggleRow`, auto-stacking `AnimatedAlign` `StudioSegmentedRow`, `tabularFigures` `StudioSliderCard`) + refactored all 5 Studio tabs.
3. **Phase 0.4.1.3 (Complete):** Clamped `34%` (`220–340dp`) `16:9` recessed `#000000` bezel + `160ms` `AnimatedSwitcher` + `48dp` `<`/`>` steppers.
4. **Phase 0.4.1.4 (Complete):** `StandbyScreen` floating toolbar (`200ms` scale/fade, `48dp`, synced dots, `StandBySplitScreen` `72%` scale, `#000000` Studio cross-fade) + responsive `2/3`-col Picker (`150ms` dismiss).

---

## 5. Main App UI Audit — Verified Findings & Solutions (v0.4 Part 2)

> Cross-checked against source files (`battery_pill.dart`, `standby_split_screen.dart`, `pomodoro_ring.dart`, `standby_screen.dart`, `amoled_theme.dart`, and all 13 faces).

### 5.1 Standby Home & Split-Screen (`standby_screen.dart`, `standby_split_screen.dart`, `battery_pill.dart`, `pomodoro_ring.dart`)
* **Problems Found:**
  1. **Equal `5:5` Split & Card Monotony (`standby_split_screen.dart`):** `MinimalDigitalClock` floats in excess left space while right-column cards (`MediaWidgetCard`, `WeatherWidgetCard`, Pomodoro row) all share identical `#0A0A0A` containers with `12–14px` text (too small at 2–3 ft desk distance). Disabled `"Weather Off"` wastes space with no tap action.
  2. **Inconsistent Focus Scale (`standby_screen.dart`):** `StandBySplitScreen` is excluded from the `90% ↔ 72%` `AnimatedScale` used by Clocks and `PomodoroRing`, and toolbar/page-dot `AnimatedOpacity` defaults to `Curves.linear` while `PageView.builder` allocates `AlwaysStoppedAnimation(opacity)` every scroll frame.
  3. **`PomodoroRing` `FittedBox` Shrinking (`pomodoro_ring.dart`):** Hardcoded `240×240` ring + `36px` gap inside `FittedBox` shrinks `START/PAUSE` and `Reset/Skip` buttons below `48×48dp` on compact screens.
  4. **`BatteryPill` Hardcoded Green (`battery_pill.dart`):** Uses `Color(0xFF00E676)` when charging regardless of user's `AmoledTheme` (breaks warm amber/red night themes).
* **Proposed Solutions:**
  * **Split-Screen Layout:** Switch to `55:45` responsive split with a subtle `1px` vertical `hairlineBorder` divider; enlarge `MediaWidgetCard` title (`16px`) & `WeatherWidgetCard` temp (`22–24px`), and make disabled `"Weather Off"` either tap-to-open-Weather-settings or hidden in Split-Screen.
  * **Motion & Dots Sync (`standby_screen.dart`):** Wrap `StandBySplitScreen` in the same `90% ↔ 72%` `AnimatedScale`; add `Cubic(0.23, 1.0, 0.32, 1.0)` + `ScaleTransition(0.96 → 1.0)` to toolbar reveal; show page dots when toolbar opens too; replace `AlwaysStoppedAnimation` with `Opacity`.
  * **Responsive `PomodoroRing`:** Replace outer `FittedBox` with `LayoutBuilder` (`ringSize = min(maxHeight * 0.8, 240.0)`) so `START/PAUSE` and `Reset/Skip` stay `>= 48dp`.
  * **Theme-Aware `BatteryPill`:** Use `theme.effectivePrimary` (or theme-harmonized tint) instead of hardcoded `#00E676`.

### 5.2 Accessibility & Contrast Floors (`amoled_theme.dart` + All Interactive Chrome)
* **Problems Found:**
  1. **`subtleText` & `dimOpacity` Contrast Failure (`amoled_theme.dart`):** `#A0A0A0` at `0.72` alpha (`~#737373`) is borderline `< 4.5:1` for `11–13px` labels, and `dimOpacity < 1.0` drops Studio & HUD labels well below `3:1`.
  2. **Sub-48dp Touch Targets (`customization_studio.dart`):** `VisualDensity.compact` on `<`/`>` buttons and `height: 32` `ChoiceChip` strip fail `48×48dp` guidelines.
  3. **Missing `Semantics`:** `BatteryPill`, `PomodoroRing`, `CustomizationStudio` rail tabs (`selected`), and `StandBySplitScreen` timer lack unified semantic labels (`MergeSemantics` + `ExcludeSemantics` on decorative icons).
* **Proposed Solutions:**
  * Raise `subtleText` floor (`>= 0.78` alpha at `dimOpacity == 1.0`) and never apply `dimOpacity` to `CustomizationStudio` / `HomePagesEditor` / `_FaceGridPickerDialog`.
  * Enforce `minHeight: 48, minWidth: 48` on all interactive controls (`StudioToggleRow`, `StudioSegmentedRow`, `<`/`>` arrows, toolbar buttons, `HomePagesEditor` actions) and add full `Semantics` (`selected`, `toggled`, `header`, `liveRegion`, `MergeSemantics`).

### 5.3 Clock Face Differentiation (6 Lookalike Digital Faces — *Completed in `0.4.2.1`–`0.4.2.2`*)
* **Problems Found:** `MinimalDigitalClock`, `BoldCondensedClock`, `PixelMatrixClock`, `TiltedBoldClock`, `MaterialExpressiveClock`, and `LiquidGlassClock` all share the same horizontal `HH:MM` row with only minor font/border tweaks.
* **Proposed Solutions (v0.4 Part 2 — Visual Preview First before coding):**
  1. **`MinimalDigitalClock`:** Keep as clean baseline.
  2. **`BoldCondensedClock`:** Redesign as **stacked editorial poster** (`HH` over `MM`, tight leading, vertical date rail, `BebasNeue` locked as display identity).
  3. **`PixelMatrixClock`:** Redesign with a **true 5×7 LED dot-matrix `CustomPainter`** (lit vs dim unlit LED dots) instead of plain text in a box.
  4. **`MaterialExpressiveClock`:** Redesign with **asymmetric M3 Expressive containers** (stadium pill for hours, squircle/circle for minutes, bold weight contrast + accent seconds badge).
  5. **`TiltedBoldClock`:** Increase kinetic angle (`±0.10–0.14 rad`) with overlapping baseline offsets and outline/filled stroke contrast.
  6. **`LiquidGlassClock`:** Redesign with layered specular top-rim highlight, refraction band, and frosted date pill (preserving ID `'liquid_glass'` for saved `homePageIds`).

### 5.4 Drag-Proxy Performance (`home_pages_editor.dart`)
* **Problem Found:** `ReorderableListView.builder` `proxyDecorator` animates a blurred `BoxShadow` (`blurRadius: 16`) on every 120Hz drag frame.
* **Proposed Solution:** Replace blurred `BoxShadow` with a crisp `1.5px` `primary` border + `1.04×` scale, and trigger `onAnimate` on scroll start/update in `_FaceGridPickerDialog` (`NotificationListener<ScrollNotification>`).
