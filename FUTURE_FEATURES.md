# Future Features Roadmap — Dock Waala

Planned and deferred enhancements beyond **`ver 0.2.r3.1`** (Project Reincarnation), prioritized for AMOLED safety, offline-first privacy, and zero bloat.

---

## 1. Phase R4 — Performance Stats HUD Face *(Design Approval Pending)*
CPU-Z / Bento-inspired live telemetry dashboard respecting non-root Android 10+ limits:
* **Live Network Speed:** Upload / Download throughput (`TrafficStats` delta).
* **Memory & Storage:** RAM used / total (`ActivityManager.MemoryInfo`) + Storage donut ring (`StatFs`).
* **Battery & Thermals:** Live temperature, voltage, charging state, and percentage.
* **System & Rendering:** Device model, Android version, and live Flutter FPS / frame-time readout (`SchedulerBinding.addTimingsCallback`).
* **Restricted Metrics:** Graceful `"Restricted"` / `"N/A"` fallback where non-root Android blocks per-core CPU %, GPU %, or hotspot client count.
* **Power Efficiency:** Polls **only while the Performance Stats page is active** so clock faces stay idle at zero redraws.

---

## 2. Phase R5 — Pac-Man Inspired Clock Face *(Design Approval Pending)*
Signature animated clock face triggered only on digit change (`ClockTickScheduler`):
1. **Chomp Phase:** Pac-Man enters from the left with animated jaw chomping across the old digit, breaking it into fading pixel crumbs.
2. **Pellet-Explosion Pop Phase:** Glowing pellet burst expands as the new digit bounces in (`Curves.elasticOut`).
3. **120Hz Boost:** Calls `DisplayModeController.boost()` only for the animation duration, then returns to `'auto'` idle.

---

## 3. Deferred Features (From Focus Dock Screenshot Analysis)
* **Depth / Visual Wallpaper Faces (`Depth_or_visual_faces.jpg`):** Custom photo/illustration backgrounds with clock numerals layered behind foreground subject cutouts.
* **Desk Reminders (`Reminder.jpg`):** Lightweight offline recurring reminder cards (e.g., hydration, posture breaks) with quiet AMOLED toast alerts.
* **Daily Quote Face (`Utilities_category_faces.jpg`):** Minimalist topographic line-art background with offline curated quotes.
* **Condensed + Info Stack & 7-Day Weather Curve:** Extended multi-day Open-Meteo forecast graph and compact side-by-side info stack.
* **Quick Settings Tile (`FocusDockTileService`):** One-tap Android Quick Settings tile to launch Dock Waala directly from the notification shade.
