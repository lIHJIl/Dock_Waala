import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/storage/dock_preferences.dart';
import '../../core/theme/amoled_theme.dart';
import '../../core/theme/studio_surface_theme.dart';
import '../clock/clock_face_registry.dart';
import '../media/media_controller.dart';
import 'home_pages_editor.dart';
import 'studio_controls.dart';

enum StudioTab { display, color, face, pages, weather, system }

/// Full-screen landscape Customization Studio with left icon rail, live mini
/// clock preview, and scrollable options pane.
class CustomizationStudio extends StatefulWidget {
  final DockSettings initialSettings;
  final String activeFaceId;
  final ValueChanged<DockSettings> onChanged;
  final StudioTab initialTab;
  final VoidCallback? onAnimate;

  const CustomizationStudio({
    super.key,
    required this.initialSettings,
    required this.activeFaceId,
    required this.onChanged,
    this.initialTab = StudioTab.display,
    this.onAnimate,
  });

  @override
  State<CustomizationStudio> createState() => _CustomizationStudioState();
}

class _CustomizationStudioState extends State<CustomizationStudio> {
  late DockSettings _settings;
  late String _activeFaceId;
  late StudioTab _tab;
  bool _editingSecondary = false;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
    _activeFaceId = widget.activeFaceId;
    _tab = widget.initialTab;
  }

  void _update(DockSettings next) {
    setState(() => _settings = next);
    widget.onChanged(next);
  }

  ClockFaceDescriptor get _activeFace {
    return ClockFaceRegistry.faces.firstWhere(
      (f) => f.id == _activeFaceId,
      orElse: () => ClockFaceRegistry.faces.first,
    );
  }

  void _stepActiveFace(int delta) {
    final faces = ClockFaceRegistry.faces;
    final idx = faces.indexWhere((f) => f.id == _activeFace.id);
    final nextIdx = (idx + delta + faces.length) % faces.length;
    setState(() => _activeFaceId = faces[nextIdx].id);
  }

  FaceOverride get _activeOverride =>
      _settings.faceOverrides[_activeFace.id] ?? const FaceOverride();

  void _updateActiveOverride(FaceOverride override) {
    final map = Map<String, FaceOverride>.from(_settings.faceOverrides);
    map[_activeFace.id] = override;
    _update(_settings.copyWith(faceOverrides: map));
  }

  void _applyPaletteColor(Color color) {
    final hex = AmoledTheme.colorToHex(color);
    if (_tab == StudioTab.face && _activeOverride.enabled) {
      _updateActiveOverride(
        _editingSecondary
            ? _activeOverride.copyWith(secondaryHex: hex)
            : _activeOverride.copyWith(primaryHex: hex),
      );
      return;
    }
    final today = DockSettings.dateKey(DateTime.now());
    _update(
      _editingSecondary
          ? _settings.copyWith(
              secondaryColorHex: hex,
              lastDailyColorDate: today,
            )
          : _settings.copyWith(
              primaryColorHex: hex,
              lastDailyColorDate: today,
            ),
    );
  }

  void _randomisePair() {
    final (primary, secondary) = AmoledTheme.randomDualTonePair();
    final today = DockSettings.dateKey(DateTime.now());
    _update(
      _settings.copyWith(
        primaryColorHex: AmoledTheme.colorToHex(primary),
        secondaryColorHex: AmoledTheme.colorToHex(secondary),
        lastDailyColorDate: today,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewTheme = _settings.resolveThemeForFace(_activeFace.id);
    final globalTheme = _settings.toTheme();
    final surface = StudioSurfaceTheme.fromAmoled(globalTheme, context);

    return Scaffold(
      backgroundColor: surface.canvas,
      body: SafeArea(
        child: Row(
          children: [
            _buildRail(globalTheme, surface),
            Container(width: 1, color: surface.cardBorder),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final previewWidth =
                      (constraints.maxWidth * 0.34).clamp(220.0, 340.0);
                  return Row(
                    children: [
                      if (_tab != StudioTab.pages) ...[
                        SizedBox(
                          width: previewWidth,
                          child: _buildPreviewPane(previewTheme, surface),
                        ),
                        Container(width: 1, color: surface.cardBorder),
                      ],
                      Expanded(
                        child: _buildOptionsPane(globalTheme, surface),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRail(AmoledTheme theme, StudioSurfaceTheme surface) {
    const items = [
      (StudioTab.display, Icons.display_settings_rounded, 'Display'),
      (StudioTab.color, Icons.palette_outlined, 'Color'),
      (StudioTab.face, Icons.text_fields_rounded, 'Face'),
      (StudioTab.pages, Icons.view_carousel_rounded, 'Pages'),
      (StudioTab.weather, Icons.cloud_outlined, 'Weather'),
      (StudioTab.system, Icons.tune_rounded, 'System'),
    ];

    return Container(
      width: 56,
      color: surface.rail,
      child: Column(
        children: [
          const SizedBox(height: 8),
          IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            color: surface.textPrimary,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: items.map((item) {
                final (tab, icon, label) = item;
                final selected = _tab == tab;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: IconButton(
                    tooltip: label,
                    icon: Icon(icon, size: 21),
                    color: selected
                        ? surface.activeForeground
                        : surface.textSecondary,
                    style: IconButton.styleFrom(
                      backgroundColor:
                          selected ? surface.activeFill : Colors.transparent,
                    ),
                    onPressed: () => setState(() => _tab = tab),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewPane(
    AmoledTheme previewTheme,
    StudioSurfaceTheme surface,
  ) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compactHeight = constraints.maxHeight < 420;
        return Padding(
          padding: EdgeInsets.all(compactHeight ? 12 : 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    decoration: BoxDecoration(
                      color: surface.previewBezel,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: surface.cardBorder,
                        width: 2,
                      ),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: Container(
                      decoration: BoxDecoration(
                        color: surface.previewBezel,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xFF1A1A1A),
                          width: 1,
                        ),
                      ),
                      padding: EdgeInsets.all(compactHeight ? 8 : 12),
                      child: Semantics(
                        label: 'Live clock preview: ${_activeFace.name}',
                        readOnly: true,
                        child: ExcludeSemantics(
                          child: RepaintBoundary(
                            child: AnimatedSwitcher(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 160),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeIn,
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: Tween<double>(begin: 0.97, end: 1.0)
                                        .animate(animation),
                                    child: child,
                                  ),
                                );
                              },
                              child: FittedBox(
                                key: ValueKey<String>(_activeFace.id),
                                fit: BoxFit.contain,
                                child: SizedBox(
                                  width: 480,
                                  height: 220,
                                  child: Center(
                                    child: _activeFace.builder(
                                      previewTheme,
                                      _settings.is24Hour,
                                      _settings.showSeconds,
                                      weatherEnabled: _settings.weatherEnabled,
                                      weatherCity: _settings.weatherCity,
                                      tempUnit: _settings.tempUnit,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: surface.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: surface.cardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Previous face',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: const Icon(Icons.chevron_left_rounded, size: 22),
                      color: surface.textPrimary,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        widget.onAnimate?.call();
                        _stepActiveFace(-1);
                      },
                    ),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _activeFace.name,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: surface.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next face',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: const Icon(Icons.chevron_right_rounded, size: 22),
                      color: surface.textPrimary,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        widget.onAnimate?.call();
                        _stepActiveFace(1);
                      },
                    ),
                  ],
                ),
              ),
              if (!compactHeight) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: ClockFaceRegistry.faces.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final face = ClockFaceRegistry.faces[index];
                      final selected = face.id == _activeFace.id;
                      return ChoiceChip(
                        label: Text(
                          face.name,
                          style: TextStyle(
                            fontSize: 12,
                            color: selected
                                ? surface.activeForeground
                                : surface.textPrimary,
                          ),
                        ),
                        selected: selected,
                        selectedColor: surface.activeFill,
                        backgroundColor: surface.track,
                        side: BorderSide(
                          color: selected
                              ? surface.activeBorder
                              : surface.cardBorder,
                        ),
                        onSelected: (_) {
                          widget.onAnimate?.call();
                          setState(() => _activeFaceId = face.id);
                        },
                      );
                    },
                  ),
                ),
              ],
              if (_tab == StudioTab.color) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: surface.accent,
                      backgroundColor: surface.card,
                      side: BorderSide(color: surface.activeBorder),
                    ),
                    icon: const Icon(Icons.shuffle_rounded, size: 16),
                    label: const Text('Randomise'),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      widget.onAnimate?.call();
                      _randomisePair();
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionsPane(AmoledTheme theme, StudioSurfaceTheme surface) {
    return Material(
      color: surface.canvas,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        children: [
          switch (_tab) {
            StudioTab.display => _buildDisplayTab(surface),
            StudioTab.color => _buildColorTab(theme, surface),
            StudioTab.face => _buildFaceTab(surface),
            StudioTab.pages => HomePagesEditor(
                settings: _settings,
                onChanged: _update,
                onAnimate: widget.onAnimate,
              ),
            StudioTab.weather => _buildWeatherTab(surface),
            StudioTab.system => _buildSystemTab(surface),
          },
        ],
      ),
    );
  }

  Widget _sectionHeading(String title, StudioSurfaceTheme surface) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        title,
        style: TextStyle(
          color: surface.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildDisplayTab(StudioSurfaceTheme surface) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Display', surface),
        StudioSectionCard(
          eyebrow: 'Time & Format',
          surface: surface,
          children: [
            StudioToggleRow(
              icon: Icons.schedule_rounded,
              title: '24-hour format',
              subtitle: 'Use 13:00 instead of 1:00 PM',
              value: _settings.is24Hour,
              surface: surface,
              onAnimate: widget.onAnimate,
              onChanged: (v) => _update(_settings.copyWith(is24Hour: v)),
            ),
            StudioToggleRow(
              icon: Icons.timer_outlined,
              title: 'Show seconds',
              subtitle: 'Updates every second when active',
              value: _settings.showSeconds,
              surface: surface,
              onAnimate: widget.onAnimate,
              onChanged: (v) => _update(_settings.copyWith(showSeconds: v)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        StudioSectionCard(
          eyebrow: 'AMOLED Protection',
          surface: surface,
          children: [
            StudioToggleRow(
              icon: Icons.open_with_rounded,
              title: 'OLED burn-in pixel shift',
              subtitle:
                  'Shifts layout slightly every ${_settings.burnInIntervalSec}s',
              value: _settings.burnInShiftEnabled,
              surface: surface,
              onAnimate: widget.onAnimate,
              onChanged: (v) =>
                  _update(_settings.copyWith(burnInShiftEnabled: v)),
            ),
            if (_settings.burnInShiftEnabled)
              StudioSegmentedRow<int>(
                icon: Icons.av_timer_rounded,
                title: 'Shift interval',
                value: _settings.burnInIntervalSec,
                surface: surface,
                onAnimate: widget.onAnimate,
                options: const [
                  StudioSegmentOption(value: 30, label: '30s'),
                  StudioSegmentOption(value: 60, label: '60s'),
                  StudioSegmentOption(value: 120, label: '120s'),
                ],
                onChanged: (sec) =>
                    _update(_settings.copyWith(burnInIntervalSec: sec)),
              ),
            StudioToggleRow(
              icon: Icons.grid_on_rounded,
              title: 'OLED burn-in grid overlay',
              subtitle: 'Subtle pixel-resting mesh flipping every minute',
              value: _settings.burnInGridEnabled,
              surface: surface,
              onAnimate: widget.onAnimate,
              onChanged: (v) =>
                  _update(_settings.copyWith(burnInGridEnabled: v)),
            ),
            StudioSliderCard(
              icon: Icons.brightness_6_outlined,
              title: 'Night dim',
              subtitle: 'Standby clock luminance',
              value: _settings.dimOpacity,
              min: 0.25,
              max: 1.0,
              divisions: 15,
              formatValue: (v) => '${(v * 100).round()}%',
              surface: surface,
              onAnimate: widget.onAnimate,
              onChanged: (v) => setState(
                () => _settings = _settings.copyWith(dimOpacity: v),
              ),
              onChangeEnd: (v) => _update(_settings.copyWith(dimOpacity: v)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildColorTab(AmoledTheme theme, StudioSurfaceTheme surface) {
    final activePrimary = AmoledTheme.hexToColor(_settings.primaryColorHex);
    final activeSecondary = AmoledTheme.hexToColor(_settings.secondaryColorHex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Color', surface),
        StudioSectionCard(
          eyebrow: 'Target & Daily Refresh',
          surface: surface,
          children: [
            StudioSegmentedRow<bool>(
              icon: Icons.colorize_rounded,
              title: 'Editing color',
              subtitle: _editingSecondary
                  ? 'Secondary accent & labels'
                  : 'Primary clock digits',
              value: _editingSecondary,
              surface: surface,
              onAnimate: widget.onAnimate,
              options: const [
                StudioSegmentOption(value: false, label: 'Primary'),
                StudioSegmentOption(value: true, label: 'Secondary'),
              ],
              onChanged: (sec) => setState(() => _editingSecondary = sec),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(backgroundColor: activePrimary, radius: 8),
                  const SizedBox(width: 6),
                  Text(
                    'Primary',
                    style: TextStyle(color: surface.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(width: 14),
                  CircleAvatar(backgroundColor: activeSecondary, radius: 8),
                  const SizedBox(width: 6),
                  Text(
                    'Secondary',
                    style: TextStyle(color: surface.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            StudioToggleRow(
              icon: Icons.autorenew_rounded,
              title: 'Refresh color daily',
              subtitle: 'New curated dual-tone pair each day',
              value: _settings.dailyColorRefresh,
              surface: surface,
              onAnimate: widget.onAnimate,
              onChanged: (v) {
                if (v) {
                  final now = DateTime.now();
                  final (p, s) = AmoledTheme.dailyDualTonePair(now);
                  _update(
                    _settings.copyWith(
                      dailyColorRefresh: true,
                      primaryColorHex: AmoledTheme.colorToHex(p),
                      secondaryColorHex: AmoledTheme.colorToHex(s),
                      lastDailyColorDate: DockSettings.dateKey(now),
                    ),
                  );
                } else {
                  _update(_settings.copyWith(dailyColorRefresh: false));
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: surface.swatchWell,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: surface.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: AmoledTheme.paletteCategories.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: TextStyle(
                        color: surface.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: entry.value.map((swatch) {
                        final currentTarget =
                            _editingSecondary ? activeSecondary : activePrimary;
                        final selected =
                            swatch.toARGB32() == currentTarget.toARGB32();
                        return GestureDetector(
                          onTap: () => _applyPaletteColor(swatch),
                          child: Container(
                            width: 32,
                            height: 32,
                            padding: EdgeInsets.all(selected ? 2 : 0),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(color: Colors.white, width: 2)
                                  : null,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: swatch,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected
                                      ? Colors.black
                                      : Colors.white.withValues(alpha: 0.18),
                                  width: selected ? 2 : 1,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildFaceTab(StudioSurfaceTheme surface) {
    final override = _activeOverride;
    final currentFont = override.enabled
        ? (override.fontFamily ?? _settings.fontFamily)
        : _settings.fontFamily;
    final currentAlign = override.enabled
        ? (override.alignment ?? _settings.clockAlignment)
        : _settings.clockAlignment;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(_activeFace.name, surface),
        StudioSectionCard(
          eyebrow: 'Per-Face Override & Layout',
          surface: surface,
          children: [
            StudioToggleRow(
              icon: Icons.tune_rounded,
              title: 'Customize this face',
              subtitle: override.enabled
                  ? 'Overrides global font, alignment, and color'
                  : 'Inherits global settings',
              value: override.enabled,
              surface: surface,
              onAnimate: widget.onAnimate,
              onChanged: (v) =>
                  _updateActiveOverride(override.copyWith(enabled: v)),
            ),
            StudioSegmentedRow<ClockAlignment>(
              icon: Icons.format_align_center_rounded,
              title: 'Alignment',
              value: currentAlign,
              surface: surface,
              onAnimate: widget.onAnimate,
              options: const [
                StudioSegmentOption(value: ClockAlignment.left, label: 'Left'),
                StudioSegmentOption(
                  value: ClockAlignment.center,
                  label: 'Center',
                ),
                StudioSegmentOption(
                  value: ClockAlignment.right,
                  label: 'Right',
                ),
              ],
              onChanged: (align) {
                if (override.enabled) {
                  _updateActiveOverride(override.copyWith(alignment: align));
                } else {
                  _update(_settings.copyWith(clockAlignment: align));
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 14),
        StudioSectionCard(
          eyebrow: 'Font',
          surface: surface,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AmoledTheme.fontOptions.map((entry) {
                  final (label, family) = entry;
                  final selected = currentFont == family;
                  return ChoiceChip(
                    label: Text(
                      label,
                      style: TextStyle(
                        fontFamily: family,
                        color: selected
                            ? surface.activeForeground
                            : surface.textPrimary,
                      ),
                    ),
                    selected: selected,
                    selectedColor: surface.activeFill,
                    backgroundColor: surface.track,
                    side: BorderSide(
                      color:
                          selected ? surface.activeBorder : surface.cardBorder,
                    ),
                    onSelected: (_) {
                      widget.onAnimate?.call();
                      if (override.enabled) {
                        _updateActiveOverride(
                          family == null
                              ? override.copyWith(clearFontFamily: true)
                              : override.copyWith(fontFamily: family),
                        );
                      } else {
                        _update(
                          family == null
                              ? _settings.copyWith(clearFontFamily: true)
                              : _settings.copyWith(fontFamily: family),
                        );
                      }
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeatherTab(StudioSurfaceTheme surface) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Weather', surface),
        StudioSectionCard(
          eyebrow: 'Open-Meteo Forecast',
          surface: surface,
          children: [
            StudioToggleRow(
              icon: Icons.cloud_outlined,
              title: 'Weather widget (Open-Meteo)',
              subtitle: 'City: ${_settings.weatherCity}',
              value: _settings.weatherEnabled,
              surface: surface,
              onAnimate: widget.onAnimate,
              onChanged: (v) => _update(_settings.copyWith(weatherEnabled: v)),
            ),
            StudioSegmentedRow<String>(
              icon: Icons.thermostat_rounded,
              title: 'Temperature unit',
              value: _settings.tempUnit,
              surface: surface,
              onAnimate: widget.onAnimate,
              options: const [
                StudioSegmentOption(value: 'C', label: '°C'),
                StudioSegmentOption(value: 'F', label: '°F'),
              ],
              onChanged: (unit) => _update(_settings.copyWith(tempUnit: unit)),
            ),
          ],
        ),
        if (_settings.weatherEnabled) ...[
          const SizedBox(height: 14),
          StudioSectionCard(
            eyebrow: 'City',
            surface: surface,
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['New Delhi', 'Mumbai', 'Bengaluru', 'London', 'Tokyo']
                      .map((city) {
                    final selected = _settings.weatherCity == city;
                    return ChoiceChip(
                      label: Text(
                        city,
                        style: TextStyle(
                          color: selected
                              ? surface.activeForeground
                              : surface.textPrimary,
                        ),
                      ),
                      selected: selected,
                      selectedColor: surface.activeFill,
                      backgroundColor: surface.track,
                      side: BorderSide(
                        color:
                            selected ? surface.activeBorder : surface.cardBorder,
                      ),
                      onSelected: (_) {
                        widget.onAnimate?.call();
                        _update(_settings.copyWith(weatherCity: city));
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildSystemTab(StudioSurfaceTheme surface) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('System', surface),
        StudioSectionCard(
          eyebrow: 'Motion & Paging',
          surface: surface,
          children: [
            StudioToggleRow(
              icon: Icons.speed_rounded,
              title: 'Adaptive refresh rate',
              subtitle: 'Max Hz on touch, auto idle',
              value: _settings.adaptiveRefreshEnabled,
              surface: surface,
              onAnimate: widget.onAnimate,
              onChanged: (v) =>
                  _update(_settings.copyWith(adaptiveRefreshEnabled: v)),
            ),
            StudioToggleRow(
              icon: Icons.all_inclusive_rounded,
              title: 'Infinite page scrolling',
              subtitle: 'Wrap around past first and last home page',
              value: _settings.infiniteScrollEnabled,
              surface: surface,
              onAnimate: widget.onAnimate,
              onChanged: (v) =>
                  _update(_settings.copyWith(infiniteScrollEnabled: v)),
            ),
            StudioSegmentedRow<int>(
              icon: Icons.swipe_rounded,
              title: 'Page auto-swipe',
              value: _settings.autoSwipeIntervalSec,
              surface: surface,
              onAnimate: widget.onAnimate,
              options: const [
                StudioSegmentOption(value: 0, label: 'Off'),
                StudioSegmentOption(value: 30, label: '30s'),
                StudioSegmentOption(value: 60, label: '1m'),
                StudioSegmentOption(value: 300, label: '5m'),
              ],
              onChanged: (sec) =>
                  _update(_settings.copyWith(autoSwipeIntervalSec: sec)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        StudioSectionCard(
          eyebrow: 'Focus & Permissions',
          surface: surface,
          children: [
            StudioSegmentedRow<int>(
              icon: Icons.timer_rounded,
              title: 'Pomodoro focus duration',
              value: _settings.pomodoroWorkMin,
              surface: surface,
              onAnimate: widget.onAnimate,
              options: const [
                StudioSegmentOption(value: 15, label: '15m'),
                StudioSegmentOption(value: 25, label: '25m'),
                StudioSegmentOption(value: 45, label: '45m'),
                StudioSegmentOption(value: 50, label: '50m'),
              ],
              onChanged: (min) =>
                  _update(_settings.copyWith(pomodoroWorkMin: min)),
            ),
            InkWell(
              onTap: () => MediaControllerBridge().openPermissionSettings(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: surface.track,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.music_note_rounded,
                            size: 18,
                            color: surface.accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Media controls (optional)',
                              style: TextStyle(
                                color: surface.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Requires manual Notification Access in system settings. '
                              'Dock Waala only reads active media session controls and '
                              'never reads personal notifications.',
                              style: TextStyle(
                                color: surface.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Access',
                        style: TextStyle(
                          color: surface.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Dock Waala · ver 0.4.3.1',
          style: TextStyle(
            color: surface.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
