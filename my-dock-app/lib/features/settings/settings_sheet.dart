import 'package:material_ui/material_ui.dart';
import '../../core/storage/dock_preferences.dart';
import '../../core/theme/amoled_theme.dart';
import '../media/media_controller.dart';

/// AMOLED-safe modal settings sheet for Dock Waala.
class SettingsSheet extends StatefulWidget {
  final DockSettings initialSettings;
  final ValueChanged<DockSettings> onChanged;

  const SettingsSheet({
    super.key,
    required this.initialSettings,
    required this.onChanged,
  });

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late DockSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
  }

  void _update(DockSettings next) {
    setState(() => _settings = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = _settings.toTheme();

    return Material(
      color: const Color(0xFF0A0A0A),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: theme.hairlineBorder, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Dock Waala Settings',
              style: TextStyle(
                color: theme.effectiveAccent,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('24-Hour Format'),
              value: _settings.is24Hour,
              activeThumbColor: theme.effectiveAccent,
              onChanged: (v) => _update(_settings.copyWith(is24Hour: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Show Seconds'),
              value: _settings.showSeconds,
              activeThumbColor: theme.effectiveAccent,
              onChanged: (v) => _update(_settings.copyWith(showSeconds: v)),
            ),
            const SizedBox(height: 8),
            Text(
              'AMOLED Accent',
              style: TextStyle(color: theme.subtleText, fontSize: 13),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: AmoledTheme.accentPresets.entries.map((entry) {
                final selected = _settings.accentName == entry.key;
                return ChoiceChip(
                  label: Text(entry.key),
                  selected: selected,
                  backgroundColor: AmoledTheme.canvasBlack,
                  selectedColor: entry.value.withValues(alpha: 0.2),
                  side: BorderSide(
                    color: selected ? entry.value : Colors.white24,
                  ),
                  labelStyle: TextStyle(
                    color: selected ? entry.value : Colors.white70,
                    fontSize: 12,
                  ),
                  onSelected: (_) =>
                      _update(_settings.copyWith(accentName: entry.key)),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('OLED Burn-In Pixel Shift'),
              subtitle: Text(
                'Shifts layout slightly every ${_settings.burnInIntervalSec}s',
                style: TextStyle(color: theme.subtleText, fontSize: 12),
              ),
              value: _settings.burnInShiftEnabled,
              activeThumbColor: theme.effectiveAccent,
              onChanged: (v) =>
                  _update(_settings.copyWith(burnInShiftEnabled: v)),
            ),
            if (_settings.burnInShiftEnabled) ...[
              Wrap(
                spacing: 8,
                children: [30, 60, 120].map((sec) {
                  final selected = _settings.burnInIntervalSec == sec;
                  return ChoiceChip(
                    label: Text('${sec}s'),
                    selected: selected,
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
              title: const Text('OLED Burn-In Grid Overlay'),
              subtitle: Text(
                'Subtle pixel-resting grid that flips every minute',
                style: TextStyle(color: theme.subtleText, fontSize: 12),
              ),
              value: _settings.burnInGridEnabled,
              activeThumbColor: theme.effectiveAccent,
              onChanged: (v) =>
                  _update(_settings.copyWith(burnInGridEnabled: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Adaptive Refresh Rate'),
              subtitle: Text(
                'Max FPS on touch & animation, lowest Hz when idle',
                style: TextStyle(color: theme.subtleText, fontSize: 12),
              ),
              value: _settings.adaptiveRefreshEnabled,
              activeThumbColor: theme.effectiveAccent,
              onChanged: (v) =>
                  _update(_settings.copyWith(adaptiveRefreshEnabled: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Infinite Page Scrolling'),
              subtitle: Text(
                'Wrap seamlessly from the last face back to the first',
                style: TextStyle(color: theme.subtleText, fontSize: 12),
              ),
              value: _settings.infiniteScrollEnabled,
              activeThumbColor: theme.effectiveAccent,
              onChanged: (v) =>
                  _update(_settings.copyWith(infiniteScrollEnabled: v)),
            ),
            const SizedBox(height: 6),
            Text(
              'Page Auto-Swipe',
              style: TextStyle(color: theme.subtleText, fontSize: 13),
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
                final selected = _settings.autoSwipeIntervalSec == sec;
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  backgroundColor: AmoledTheme.canvasBlack,
                  onSelected: (_) =>
                      _update(_settings.copyWith(autoSwipeIntervalSec: sec)),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Night Dim',
                  style: TextStyle(color: theme.subtleText, fontSize: 13),
                ),
                Expanded(
                  child: Slider(
                    min: 0.25,
                    max: 1.0,
                    divisions: 15,
                    value: _settings.dimOpacity,
                    activeColor: theme.effectiveAccent,
                    onChanged: (v) =>
                        _update(_settings.copyWith(dimOpacity: v)),
                  ),
                ),
                Text(
                  '${(_settings.dimOpacity * 100).round()}%',
                  style: TextStyle(color: theme.subtleText, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Pomodoro Focus Duration',
              style: TextStyle(color: theme.subtleText, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [15, 25, 45, 50].map((min) {
                final selected = _settings.pomodoroWorkMin == min;
                return ChoiceChip(
                  label: Text('${min}m'),
                  selected: selected,
                  backgroundColor: AmoledTheme.canvasBlack,
                  onSelected: (_) =>
                      _update(_settings.copyWith(pomodoroWorkMin: min)),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Weather Widget (Open-Meteo)'),
              subtitle: Text(
                'City: ${_settings.weatherCity}',
                style: TextStyle(color: theme.subtleText, fontSize: 12),
              ),
              value: _settings.weatherEnabled,
              activeThumbColor: theme.effectiveAccent,
              onChanged: (v) =>
                  _update(_settings.copyWith(weatherEnabled: v)),
            ),
            if (_settings.weatherEnabled)
              Wrap(
                spacing: 8,
                children: ['New Delhi', 'Mumbai', 'Bengaluru', 'London', 'Tokyo']
                    .map((city) {
                  final selected = _settings.weatherCity == city;
                  return ChoiceChip(
                    label: Text(city),
                    selected: selected,
                    backgroundColor: AmoledTheme.canvasBlack,
                    onSelected: (_) =>
                        _update(_settings.copyWith(weatherCity: city)),
                  );
                }).toList(),
              ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Media Controls (Optional)'),
              subtitle: Text(
                'Requires manual Notification Access in system settings. '
                'Dock Waala only reads active media session controls and '
                'never reads personal notifications.',
                style: TextStyle(color: theme.subtleText, fontSize: 12),
              ),
              trailing: TextButton(
                onPressed: () =>
                    MediaControllerBridge().openPermissionSettings(),
                child: Text(
                  'Access',
                  style: TextStyle(color: theme.effectiveAccent),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
