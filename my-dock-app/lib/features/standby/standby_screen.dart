import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/display/display_mode_controller.dart';
import '../../core/storage/dock_preferences.dart';
import '../../core/theme/amoled_theme.dart';
import '../../core/widgets/oled_burn_in_grid.dart';
import '../../core/widgets/oled_burn_in_guard.dart';
import '../battery/battery_pill.dart';
import '../clock/clock_face_registry.dart';
import '../pomodoro/pomodoro_controller.dart';
import '../pomodoro/pomodoro_ring.dart';
import '../settings/settings_sheet.dart';
import 'standby_split_screen.dart';

/// Full-screen landscape AMOLED standby stage for Dock Waala.
class StandbyScreen extends StatefulWidget {
  final DockPreferences? preferences;
  final DockSettings? initialSettings;

  const StandbyScreen({
    super.key,
    this.preferences,
    this.initialSettings,
  });

  @override
  State<StandbyScreen> createState() => _StandbyScreenState();
}

class _StandbyScreenState extends State<StandbyScreen> {
  static int get _pageCount => ClockFaceRegistry.faces.length + 2;
  static int get _pomodoroPageIndex => ClockFaceRegistry.faces.length;
  static int get _splitScreenPageIndex => ClockFaceRegistry.faces.length + 1;

  late final DockPreferences _preferences;
  late DockSettings _settings;
  late PageController _pageController;
  late final PomodoroController _pomodoroController;
  late final DisplayModeController _displayController;
  bool _toolbarVisible = false;
  Timer? _hideToolbarTimer;

  @override
  void initState() {
    super.initState();
    _preferences = widget.preferences ?? DockPreferences();
    _settings = widget.initialSettings ?? const DockSettings();
    _pomodoroController = PomodoroController(
      workMin: _settings.pomodoroWorkMin,
      shortBreakMin: _settings.pomodoroShortBreakMin,
      longBreakMin: _settings.pomodoroLongBreakMin,
      dailyTarget: _settings.pomodoroDailyTarget,
      completedToday: _settings.pomodoroCompletedToday,
      onCompletedTodayChanged: (count) {
        _onSettingsChanged(
          _settings.copyWith(
            pomodoroCompletedToday: count,
            pomodoroLastDate: DockPreferences.todayIso(),
          ),
        );
      },
    );
    _pageController = PageController(
      initialPage: _settings.clockFaceIndex.clamp(0, _pageCount - 1),
    );
    _displayController = DisplayModeController(
      enabled: _settings.adaptiveRefreshEnabled,
    );
    _displayController.applyInitialMode();
    _enterStandbyMode();
    if (widget.initialSettings == null) {
      _loadSavedSettings();
    }
  }

  Future<void> _loadSavedSettings() async {
    try {
      final loaded = await _preferences.load();
      if (!mounted) return;
      final clampedPage = loaded.clockFaceIndex.clamp(0, _pageCount - 1);
      setState(() => _settings = loaded);
      _displayController.setEnabled(loaded.adaptiveRefreshEnabled);
      _pomodoroController.updateConfig(
        workMin: loaded.pomodoroWorkMin,
        shortBreakMin: loaded.pomodoroShortBreakMin,
        longBreakMin: loaded.pomodoroLongBreakMin,
        dailyTarget: loaded.pomodoroDailyTarget,
        completedToday: loaded.pomodoroCompletedToday,
      );
      if (_pageController.hasClients) {
        _pageController.jumpToPage(clampedPage);
      }
    } catch (_) {}
  }

  Future<void> _enterStandbyMode() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    try {
      await WakelockPlus.enable();
    } catch (_) {}
  }

  void _revealToolbar() {
    _displayController.boost();
    _hideToolbarTimer?.cancel();
    setState(() => _toolbarVisible = true);
    _hideToolbarTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      setState(() => _toolbarVisible = false);
    });
  }

  Future<void> _onSettingsChanged(DockSettings updated) async {
    setState(() => _settings = updated);
    _displayController.setEnabled(updated.adaptiveRefreshEnabled);
    _pomodoroController.updateConfig(
      workMin: updated.pomodoroWorkMin,
      shortBreakMin: updated.pomodoroShortBreakMin,
      longBreakMin: updated.pomodoroLongBreakMin,
      dailyTarget: updated.pomodoroDailyTarget,
      completedToday: updated.pomodoroCompletedToday,
    );
    try {
      await _preferences.save(updated);
    } catch (_) {}
  }

  void _openSettingsSheet() {
    _displayController.boost();
    _hideToolbarTimer?.cancel();
    setState(() => _toolbarVisible = false);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SettingsSheet(
        initialSettings: _settings,
        onChanged: _onSettingsChanged,
      ),
    );
  }

  void _toggleQuickDim() {
    final nextOpacity = _settings.dimOpacity > 0.5 ? 0.35 : 1.0;
    _onSettingsChanged(_settings.copyWith(dimOpacity: nextOpacity));
    _revealToolbar();
  }

  @override
  void dispose() {
    _hideToolbarTimer?.cancel();
    _pageController.dispose();
    _pomodoroController.dispose();
    _displayController.dispose();
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _settings.toTheme();

    return Scaffold(
      backgroundColor: AmoledTheme.canvasBlack,
      body: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _displayController.boost(),
        onPointerMove: (_) => _displayController.boost(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _revealToolbar,
          child: SafeArea(
          child: SizedBox.expand(
            child: Stack(
              children: [
                OledBurnInGuard(
                  enabled: _settings.burnInShiftEnabled,
                  shiftInterval: Duration(seconds: _settings.burnInIntervalSec),
                  child: Stack(
                    children: [
                      PageView(
                        controller: _pageController,
                        onPageChanged: (index) {
                          _onSettingsChanged(
                            _settings.copyWith(clockFaceIndex: index),
                          );
                        },
                        children: [
                          ...ClockFaceRegistry.faces.map(
                            (face) => Center(
                              child: FractionallySizedBox(
                                widthFactor: 0.72,
                                heightFactor: 0.72,
                                child: face.builder(
                                  theme,
                                  _settings.is24Hour,
                                  _settings.showSeconds,
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: FractionallySizedBox(
                              widthFactor: 0.72,
                              heightFactor: 0.72,
                              child: PomodoroRing(
                                controller: _pomodoroController,
                                theme: theme,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 16,
                            ),
                            child: StandBySplitScreen(
                              theme: theme,
                              is24Hour: _settings.is24Hour,
                              showSeconds: _settings.showSeconds,
                              weatherEnabled: _settings.weatherEnabled,
                              weatherCity: _settings.weatherCity,
                              pomodoroController: _pomodoroController,
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        bottom: 20,
                        left: 24,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(_pageCount, (index) {
                            final active = _settings.clockFaceIndex == index;
                            return Container(
                              width: active ? 16 : 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: active
                                    ? theme.effectiveAccent
                                    : theme.hairlineBorder,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          }),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        right: 24,
                        child: BatteryPill(theme: theme),
                      ),
                    ],
                  ),
                ),
                OledBurnInGrid(enabled: _settings.burnInGridEnabled),
                Positioned(
                  top: 12,
                  right: 20,
                  child: AnimatedOpacity(
                    opacity: _toolbarVisible ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    child: IgnorePointer(
                      ignoring: !_toolbarVisible,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A0A0A),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: theme.hairlineBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Split-Screen StandBy',
                              icon: Icon(
                                Icons.view_column_outlined,
                                color: _settings.clockFaceIndex ==
                                        _splitScreenPageIndex
                                    ? theme.effectiveAccent
                                    : theme.subtleText,
                                size: 20,
                              ),
                              onPressed: () {
                                _pageController.animateToPage(
                                  _splitScreenPageIndex,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOut,
                                );
                                _revealToolbar();
                              },
                            ),
                            IconButton(
                              tooltip: 'Focus Timer',
                              icon: Icon(
                                Icons.timer_outlined,
                                color: _settings.clockFaceIndex ==
                                        _pomodoroPageIndex
                                    ? theme.effectiveAccent
                                    : theme.subtleText,
                                size: 20,
                              ),
                              onPressed: () {
                                _pageController.animateToPage(
                                  _pomodoroPageIndex,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOut,
                                );
                                _revealToolbar();
                              },
                            ),
                            IconButton(
                              tooltip: 'Quick Dim',
                              icon: Icon(
                                _settings.dimOpacity <= 0.5
                                    ? Icons.brightness_low_rounded
                                    : Icons.brightness_high_rounded,
                                color: theme.subtleText,
                                size: 20,
                              ),
                              onPressed: _toggleQuickDim,
                            ),
                            IconButton(
                              tooltip: 'Settings',
                              icon: Icon(
                                Icons.tune_rounded,
                                color: theme.effectiveAccent,
                                size: 20,
                              ),
                              onPressed: _openSettingsSheet,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
