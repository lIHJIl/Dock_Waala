import 'package:material_ui/material_ui.dart';
import '../../core/storage/dock_preferences.dart';
import '../../core/theme/amoled_theme.dart';
import '../clock/clock_face_registry.dart';
import '../media/media_controller.dart';
import 'home_pages_editor.dart';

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

    return Scaffold(
      backgroundColor: AmoledTheme.canvasBlack,
      body: SafeArea(
        child: Row(
          children: [
            _buildRail(globalTheme),
            Container(width: 1, color: Colors.white.withValues(alpha: 0.12)),
            if (_tab != StudioTab.pages) ...[
              Expanded(
                flex: 4,
                child: _buildPreviewPane(previewTheme, globalTheme),
              ),
              Container(width: 1, color: Colors.white.withValues(alpha: 0.12)),
            ],
            Expanded(
              flex: 5,
              child: _buildOptionsPane(globalTheme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRail(AmoledTheme theme) {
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
      color: AmoledTheme.railSurface,
      child: Column(
        children: [
          const SizedBox(height: 8),
          IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            color: Colors.white.withValues(alpha: 0.85),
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
                        ? theme.effectivePrimary
                        : Colors.white.withValues(alpha: 0.5),
                    style: IconButton.styleFrom(
                      backgroundColor: selected
                          ? theme.effectivePrimary.withValues(alpha: 0.14)
                          : Colors.transparent,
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

  Widget _buildPreviewPane(AmoledTheme previewTheme, AmoledTheme globalTheme) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AmoledTheme.canvasBlack,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.16),
                ),
              ),
              child: FittedBox(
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
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous face',
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
                color: Colors.white.withValues(alpha: 0.72),
                visualDensity: VisualDensity.compact,
                onPressed: () => _stepActiveFace(-1),
              ),
              Expanded(
                child: Text(
                  _activeFace.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Next face',
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
                color: Colors.white.withValues(alpha: 0.72),
                visualDensity: VisualDensity.compact,
                onPressed: () => _stepActiveFace(1),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 32,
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
                    style: const TextStyle(fontSize: 11),
                  ),
                  visualDensity: VisualDensity.compact,
                  selected: selected,
                  backgroundColor: AmoledTheme.canvasBlack,
                  onSelected: (_) => setState(() => _activeFaceId = face.id),
                );
              },
            ),
          ),
          if (_tab == StudioTab.color) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: globalTheme.effectivePrimary,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                icon: const Icon(Icons.shuffle_rounded, size: 16),
                label: const Text('Randomise'),
                onPressed: _randomisePair,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOptionsPane(AmoledTheme theme) {
    return Material(
      color: AmoledTheme.canvasBlack,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        children: [
          switch (_tab) {
            StudioTab.display => _buildDisplayTab(theme),
            StudioTab.color => _buildColorTab(theme),
            StudioTab.face => _buildFaceTab(theme),
            StudioTab.pages => HomePagesEditor(
                settings: _settings,
                onChanged: _update,
                onAnimate: widget.onAnimate,
              ),
            StudioTab.weather => _buildWeatherTab(theme),
            StudioTab.system => _buildSystemTab(theme),
          },
        ],
      ),
    );
  }

  Widget _sectionHeading(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.92),
          fontSize: 19,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDisplayTab(AmoledTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Display'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('24-hour format'),
          value: _settings.is24Hour,
          activeThumbColor: theme.effectivePrimary,
          onChanged: (v) => _update(_settings.copyWith(is24Hour: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Show seconds'),
          value: _settings.showSeconds,
          activeThumbColor: theme.effectivePrimary,
          onChanged: (v) => _update(_settings.copyWith(showSeconds: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('OLED burn-in pixel shift'),
          subtitle: Text(
            'Shifts layout slightly every ${_settings.burnInIntervalSec}s',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.54)),
          ),
          value: _settings.burnInShiftEnabled,
          activeThumbColor: theme.effectivePrimary,
          onChanged: (v) =>
              _update(_settings.copyWith(burnInShiftEnabled: v)),
        ),
        if (_settings.burnInShiftEnabled) ...[
          Wrap(
            spacing: 8,
            children: [30, 60, 120].map((sec) {
              return ChoiceChip(
                label: Text('${sec}s'),
                selected: _settings.burnInIntervalSec == sec,
                backgroundColor: AmoledTheme.canvasBlack,
                onSelected: (_) =>
                    _update(_settings.copyWith(burnInIntervalSec: sec)),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('OLED burn-in grid overlay'),
          subtitle: Text(
            'Subtle pixel-resting mesh flipping every minute',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.54)),
          ),
          value: _settings.burnInGridEnabled,
          activeThumbColor: theme.effectivePrimary,
          onChanged: (v) => _update(_settings.copyWith(burnInGridEnabled: v)),
        ),
        Row(
          children: [
            Text(
              'Night dim',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
            ),
            Expanded(
              child: Slider(
                min: 0.25,
                max: 1.0,
                divisions: 15,
                value: _settings.dimOpacity,
                activeColor: theme.effectivePrimary,
                onChanged: (v) => _update(_settings.copyWith(dimOpacity: v)),
              ),
            ),
            Text(
              '${(_settings.dimOpacity * 100).round()}%',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.54),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildColorTab(AmoledTheme theme) {
    final activePrimary = AmoledTheme.hexToColor(_settings.primaryColorHex);
    final activeSecondary = AmoledTheme.hexToColor(_settings.secondaryColorHex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Color'),
        Row(
          children: [
            ChoiceChip(
              label: const Text('Primary'),
              avatar: CircleAvatar(backgroundColor: activePrimary, radius: 7),
              selected: !_editingSecondary,
              backgroundColor: AmoledTheme.canvasBlack,
              onSelected: (_) => setState(() => _editingSecondary = false),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Secondary'),
              avatar: CircleAvatar(backgroundColor: activeSecondary, radius: 7),
              selected: _editingSecondary,
              backgroundColor: AmoledTheme.canvasBlack,
              onSelected: (_) => setState(() => _editingSecondary = true),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Refresh color daily'),
          value: _settings.dailyColorRefresh,
          activeThumbColor: theme.effectivePrimary,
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
        ...AmoledTheme.paletteCategories.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 13,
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
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: swatch,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.16),
                            width: selected ? 2.5 : 1,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFaceTab(AmoledTheme theme) {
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
        _sectionHeading(_activeFace.name),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Customize this face'),
          subtitle: Text(
            override.enabled
                ? 'Overrides global font, alignment, and color'
                : 'Inherits global settings',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.54)),
          ),
          value: override.enabled,
          activeThumbColor: theme.effectivePrimary,
          onChanged: (v) => _updateActiveOverride(override.copyWith(enabled: v)),
        ),
        const SizedBox(height: 10),
        Text(
          'Alignment',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: ClockAlignment.values.map((align) {
            final label = switch (align) {
              ClockAlignment.left => 'Left',
              ClockAlignment.center => 'Center',
              ClockAlignment.right => 'Right',
            };
            return ChoiceChip(
              label: Text(label),
              selected: currentAlign == align,
              backgroundColor: AmoledTheme.canvasBlack,
              onSelected: (_) {
                if (override.enabled) {
                  _updateActiveOverride(override.copyWith(alignment: align));
                } else {
                  _update(_settings.copyWith(clockAlignment: align));
                }
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Text(
          'Font',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AmoledTheme.fontOptions.map((entry) {
            final (label, family) = entry;
            return ChoiceChip(
              label: Text(
                label,
                style: TextStyle(fontFamily: family),
              ),
              selected: currentFont == family,
              backgroundColor: AmoledTheme.canvasBlack,
              onSelected: (_) {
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
      ],
    );
  }

  Widget _buildWeatherTab(AmoledTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Weather'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Weather widget (Open-Meteo)'),
          subtitle: Text(
            'City: ${_settings.weatherCity}',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.54)),
          ),
          value: _settings.weatherEnabled,
          activeThumbColor: theme.effectivePrimary,
          onChanged: (v) => _update(_settings.copyWith(weatherEnabled: v)),
        ),
        const SizedBox(height: 10),
        Text(
          'Temperature unit',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: ['C', 'F'].map((unit) {
            return ChoiceChip(
              label: Text('°$unit'),
              selected: _settings.tempUnit == unit,
              backgroundColor: AmoledTheme.canvasBlack,
              onSelected: (_) => _update(_settings.copyWith(tempUnit: unit)),
            );
          }).toList(),
        ),
        if (_settings.weatherEnabled) ...[
          const SizedBox(height: 14),
          Text(
            'City',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['New Delhi', 'Mumbai', 'Bengaluru', 'London', 'Tokyo']
                .map((city) {
              return ChoiceChip(
                label: Text(city),
                selected: _settings.weatherCity == city,
                backgroundColor: AmoledTheme.canvasBlack,
                onSelected: (_) =>
                    _update(_settings.copyWith(weatherCity: city)),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildSystemTab(AmoledTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('System'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Adaptive refresh rate'),
          subtitle: Text(
            'Max Hz on touch, auto idle',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.54)),
          ),
          value: _settings.adaptiveRefreshEnabled,
          activeThumbColor: theme.effectivePrimary,
          onChanged: (v) =>
              _update(_settings.copyWith(adaptiveRefreshEnabled: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Infinite page scrolling'),
          value: _settings.infiniteScrollEnabled,
          activeThumbColor: theme.effectivePrimary,
          onChanged: (v) =>
              _update(_settings.copyWith(infiniteScrollEnabled: v)),
        ),
        const SizedBox(height: 6),
        Text(
          'Page auto-swipe',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: const [
            (0, 'Off'),
            (30, '30s'),
            (60, '1m'),
            (300, '5m'),
          ].map((entry) {
            final (sec, label) = entry;
            return ChoiceChip(
              label: Text(label),
              selected: _settings.autoSwipeIntervalSec == sec,
              backgroundColor: AmoledTheme.canvasBlack,
              onSelected: (_) =>
                  _update(_settings.copyWith(autoSwipeIntervalSec: sec)),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Text(
          'Pomodoro focus duration',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [15, 25, 45, 50].map((min) {
            return ChoiceChip(
              label: Text('${min}m'),
              selected: _settings.pomodoroWorkMin == min,
              backgroundColor: AmoledTheme.canvasBlack,
              onSelected: (_) =>
                  _update(_settings.copyWith(pomodoroWorkMin: min)),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Media controls (optional)'),
          subtitle: Text(
            'Requires manual Notification Access in system settings. '
            'Dock Waala only reads active media session controls and '
            'never reads personal notifications.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.54),
              fontSize: 12,
            ),
          ),
          trailing: TextButton(
            onPressed: () => MediaControllerBridge().openPermissionSettings(),
            child: Text(
              'Access',
              style: TextStyle(color: theme.effectivePrimary),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Dock Waala · ver 0.3.4',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.35),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
