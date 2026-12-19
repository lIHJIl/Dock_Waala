import 'package:shared_preferences/shared_preferences.dart';
import '../theme/amoled_theme.dart';

/// Immutable offline settings & Pomodoro stats model for Dock Waala.
class DockSettings {
  final bool is24Hour;
  final bool showSeconds;
  final int clockFaceIndex;
  final String accentName;
  final bool burnInShiftEnabled;
  final int burnInIntervalSec;
  final bool burnInGridEnabled;
  final bool adaptiveRefreshEnabled;
  final double dimOpacity;
  final int pomodoroWorkMin;
  final int pomodoroShortBreakMin;
  final int pomodoroLongBreakMin;
  final int pomodoroDailyTarget;
  final int pomodoroCompletedToday;
  final String pomodoroLastDate;
  final bool weatherEnabled;
  final String weatherCity;

  const DockSettings({
    this.is24Hour = false,
    this.showSeconds = false,
    this.clockFaceIndex = 0,
    this.accentName = 'Pure White',
    this.burnInShiftEnabled = true,
    this.burnInIntervalSec = 60,
    this.burnInGridEnabled = true,
    this.adaptiveRefreshEnabled = true,
    this.dimOpacity = 1.0,
    this.pomodoroWorkMin = 25,
    this.pomodoroShortBreakMin = 5,
    this.pomodoroLongBreakMin = 15,
    this.pomodoroDailyTarget = 6,
    this.pomodoroCompletedToday = 0,
    this.pomodoroLastDate = '',
    this.weatherEnabled = false,
    this.weatherCity = 'New Delhi',
  });

  DockSettings copyWith({
    bool? is24Hour,
    bool? showSeconds,
    int? clockFaceIndex,
    String? accentName,
    bool? burnInShiftEnabled,
    int? burnInIntervalSec,
    bool? burnInGridEnabled,
    bool? adaptiveRefreshEnabled,
    double? dimOpacity,
    int? pomodoroWorkMin,
    int? pomodoroShortBreakMin,
    int? pomodoroLongBreakMin,
    int? pomodoroDailyTarget,
    int? pomodoroCompletedToday,
    String? pomodoroLastDate,
    bool? weatherEnabled,
    String? weatherCity,
  }) {
    return DockSettings(
      is24Hour: is24Hour ?? this.is24Hour,
      showSeconds: showSeconds ?? this.showSeconds,
      clockFaceIndex: clockFaceIndex ?? this.clockFaceIndex,
      accentName: accentName ?? this.accentName,
      burnInShiftEnabled: burnInShiftEnabled ?? this.burnInShiftEnabled,
      burnInIntervalSec: burnInIntervalSec ?? this.burnInIntervalSec,
      burnInGridEnabled: burnInGridEnabled ?? this.burnInGridEnabled,
      adaptiveRefreshEnabled:
          adaptiveRefreshEnabled ?? this.adaptiveRefreshEnabled,
      dimOpacity: dimOpacity ?? this.dimOpacity,
      pomodoroWorkMin: pomodoroWorkMin ?? this.pomodoroWorkMin,
      pomodoroShortBreakMin:
          pomodoroShortBreakMin ?? this.pomodoroShortBreakMin,
      pomodoroLongBreakMin: pomodoroLongBreakMin ?? this.pomodoroLongBreakMin,
      pomodoroDailyTarget: pomodoroDailyTarget ?? this.pomodoroDailyTarget,
      pomodoroCompletedToday:
          pomodoroCompletedToday ?? this.pomodoroCompletedToday,
      pomodoroLastDate: pomodoroLastDate ?? this.pomodoroLastDate,
      weatherEnabled: weatherEnabled ?? this.weatherEnabled,
      weatherCity: weatherCity ?? this.weatherCity,
    );
  }

  AmoledTheme toTheme() {
    final color = AmoledTheme.accentPresets[accentName] ??
        AmoledTheme.accentPresets.values.first;
    return AmoledTheme(
      accentColor: color,
      dimOpacity: dimOpacity.clamp(0.25, 1.0),
    );
  }
}

/// Offline-only persistence wrapper backed by SharedPreferences.
class DockPreferences {
  static const _kIs24Hour = 'clock_is_24h';
  static const _kShowSeconds = 'clock_show_seconds';
  static const _kClockFaceIndex = 'clock_face_index';
  static const _kAccentName = 'theme_accent_name';
  static const _kShiftEnabled = 'oled_shift_enabled';
  static const _kShiftInterval = 'oled_shift_interval_sec';
  static const _kGridEnabled = 'oled_grid_enabled';
  static const _kAdaptiveRefresh = 'display_adaptive_refresh';
  static const _kDimOpacity = 'oled_dim_opacity';
  static const _kPomoWorkMin = 'pomo_work_min';
  static const _kPomoShortBreakMin = 'pomo_short_break_min';
  static const _kPomoLongBreakMin = 'pomo_long_break_min';
  static const _kPomoDailyTarget = 'pomo_daily_target';
  static const _kPomoCompletedToday = 'pomo_completed_today';
  static const _kPomoLastDate = 'pomo_last_date';
  static const _kWeatherEnabled = 'weather_enabled';
  static const _kWeatherCity = 'weather_city';

  static String todayIso([DateTime? now]) {
    final d = now ?? DateTime.now();
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  Future<DockSettings> load({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    final today = todayIso(now);
    final savedDate = prefs.getString(_kPomoLastDate) ?? '';
    final completedToday =
        savedDate == today ? (prefs.getInt(_kPomoCompletedToday) ?? 0) : 0;

    return DockSettings(
      is24Hour: prefs.getBool(_kIs24Hour) ?? false,
      showSeconds: prefs.getBool(_kShowSeconds) ?? false,
      clockFaceIndex: prefs.getInt(_kClockFaceIndex) ?? 0,
      accentName: prefs.getString(_kAccentName) ?? 'Pure White',
      burnInShiftEnabled: prefs.getBool(_kShiftEnabled) ?? true,
      burnInIntervalSec: prefs.getInt(_kShiftInterval) ?? 60,
      burnInGridEnabled: prefs.getBool(_kGridEnabled) ?? true,
      adaptiveRefreshEnabled: prefs.getBool(_kAdaptiveRefresh) ?? true,
      dimOpacity: (prefs.getDouble(_kDimOpacity) ?? 1.0).clamp(0.25, 1.0),
      pomodoroWorkMin: prefs.getInt(_kPomoWorkMin) ?? 25,
      pomodoroShortBreakMin: prefs.getInt(_kPomoShortBreakMin) ?? 5,
      pomodoroLongBreakMin: prefs.getInt(_kPomoLongBreakMin) ?? 15,
      pomodoroDailyTarget: prefs.getInt(_kPomoDailyTarget) ?? 6,
      pomodoroCompletedToday: completedToday,
      pomodoroLastDate: today,
      weatherEnabled: prefs.getBool(_kWeatherEnabled) ?? false,
      weatherCity: prefs.getString(_kWeatherCity) ?? 'New Delhi',
    );
  }

  Future<void> save(DockSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setBool(_kIs24Hour, settings.is24Hour),
      prefs.setBool(_kShowSeconds, settings.showSeconds),
      prefs.setInt(_kClockFaceIndex, settings.clockFaceIndex),
      prefs.setString(_kAccentName, settings.accentName),
      prefs.setBool(_kShiftEnabled, settings.burnInShiftEnabled),
      prefs.setInt(_kShiftInterval, settings.burnInIntervalSec),
      prefs.setBool(_kGridEnabled, settings.burnInGridEnabled),
      prefs.setBool(_kAdaptiveRefresh, settings.adaptiveRefreshEnabled),
      prefs.setDouble(_kDimOpacity, settings.dimOpacity),
      prefs.setInt(_kPomoWorkMin, settings.pomodoroWorkMin),
      prefs.setInt(_kPomoShortBreakMin, settings.pomodoroShortBreakMin),
      prefs.setInt(_kPomoLongBreakMin, settings.pomodoroLongBreakMin),
      prefs.setInt(_kPomoDailyTarget, settings.pomodoroDailyTarget),
      prefs.setInt(_kPomoCompletedToday, settings.pomodoroCompletedToday),
      prefs.setString(_kPomoLastDate, settings.pomodoroLastDate),
      prefs.setBool(_kWeatherEnabled, settings.weatherEnabled),
      prefs.setString(_kWeatherCity, settings.weatherCity),
    ]);
  }
}
