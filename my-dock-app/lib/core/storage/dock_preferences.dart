import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/amoled_theme.dart';
import '../../features/clock/clock_face_registry.dart';

/// Optional per-face visual customization override.
class FaceOverride {
  final bool enabled;
  final String? primaryHex;
  final String? secondaryHex;
  final String? fontFamily;
  final ClockAlignment? alignment;

  const FaceOverride({
    this.enabled = false,
    this.primaryHex,
    this.secondaryHex,
    this.fontFamily,
    this.alignment,
  });

  FaceOverride copyWith({
    bool? enabled,
    String? primaryHex,
    String? secondaryHex,
    String? fontFamily,
    bool clearFontFamily = false,
    ClockAlignment? alignment,
  }) {
    return FaceOverride(
      enabled: enabled ?? this.enabled,
      primaryHex: primaryHex ?? this.primaryHex,
      secondaryHex: secondaryHex ?? this.secondaryHex,
      fontFamily: clearFontFamily ? null : (fontFamily ?? this.fontFamily),
      alignment: alignment ?? this.alignment,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'primaryHex': primaryHex,
        'secondaryHex': secondaryHex,
        'fontFamily': fontFamily,
        'alignment': alignment?.name,
      };

  factory FaceOverride.fromJson(Map<String, dynamic> json) {
    final alignName = json['alignment'] as String?;
    ClockAlignment? align;
    if (alignName != null) {
      align = ClockAlignment.values.firstWhere(
        (v) => v.name == alignName,
        orElse: () => ClockAlignment.center,
      );
    }
    return FaceOverride(
      enabled: (json['enabled'] as bool?) ?? false,
      primaryHex: json['primaryHex'] as String?,
      secondaryHex: json['secondaryHex'] as String?,
      fontFamily: json['fontFamily'] as String?,
      alignment: align,
    );
  }
}

/// Immutable offline settings & Pomodoro stats model for Dock Waala.
class DockSettings {
  final bool is24Hour;
  final bool showSeconds;
  final int clockFaceIndex;
  final String accentName;
  final String primaryColorHex;
  final String secondaryColorHex;
  final bool dailyColorRefresh;
  final String? lastDailyColorDate;
  final String? fontFamily;
  final ClockAlignment clockAlignment;
  final Map<String, FaceOverride> faceOverrides;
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
  final String tempUnit;
  final bool infiniteScrollEnabled;
  final int autoSwipeIntervalSec;
  final List<String>? homePageIds;

  List<String> get resolvedHomePageIds =>
      (homePageIds == null || homePageIds!.isEmpty)
          ? HomePageRegistry.defaultPageIds
          : homePageIds!;

  const DockSettings({
    this.is24Hour = false,
    this.showSeconds = false,
    this.clockFaceIndex = 0,
    this.accentName = 'Pure White',
    this.primaryColorHex = '#FFFFFF',
    this.secondaryColorHex = '#A0A0A0',
    this.dailyColorRefresh = false,
    this.lastDailyColorDate,
    this.fontFamily,
    this.clockAlignment = ClockAlignment.center,
    this.faceOverrides = const {},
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
    this.tempUnit = 'C',
    this.infiniteScrollEnabled = false,
    this.autoSwipeIntervalSec = 0,
    this.homePageIds,
  });

  DockSettings copyWith({
    bool? is24Hour,
    bool? showSeconds,
    int? clockFaceIndex,
    String? accentName,
    String? primaryColorHex,
    String? secondaryColorHex,
    bool? dailyColorRefresh,
    String? lastDailyColorDate,
    String? fontFamily,
    bool clearFontFamily = false,
    ClockAlignment? clockAlignment,
    Map<String, FaceOverride>? faceOverrides,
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
    String? tempUnit,
    bool? infiniteScrollEnabled,
    int? autoSwipeIntervalSec,
    List<String>? homePageIds,
  }) {
    return DockSettings(
      is24Hour: is24Hour ?? this.is24Hour,
      showSeconds: showSeconds ?? this.showSeconds,
      clockFaceIndex: clockFaceIndex ?? this.clockFaceIndex,
      accentName: accentName ?? this.accentName,
      primaryColorHex: primaryColorHex ?? this.primaryColorHex,
      secondaryColorHex: secondaryColorHex ?? this.secondaryColorHex,
      dailyColorRefresh: dailyColorRefresh ?? this.dailyColorRefresh,
      lastDailyColorDate: lastDailyColorDate ?? this.lastDailyColorDate,
      fontFamily: clearFontFamily ? null : (fontFamily ?? this.fontFamily),
      clockAlignment: clockAlignment ?? this.clockAlignment,
      faceOverrides: faceOverrides ?? this.faceOverrides,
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
      tempUnit: tempUnit ?? this.tempUnit,
      infiniteScrollEnabled:
          infiniteScrollEnabled ?? this.infiniteScrollEnabled,
      autoSwipeIntervalSec: autoSwipeIntervalSec ?? this.autoSwipeIntervalSec,
      homePageIds: homePageIds ?? this.homePageIds,
    );
  }

  static String dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// Resolves the global AmoledTheme (respecting daily color refresh).
  AmoledTheme toTheme({DateTime? now}) {
    final effectiveNow = now ?? DateTime.now();
    final today = dateKey(effectiveNow);
    final useDailyPair = dailyColorRefresh && lastDailyColorDate != today;
    final (dailyPrimary, dailySecondary) =
        AmoledTheme.dailyDualTonePair(effectiveNow);
    final primary = useDailyPair
        ? dailyPrimary
        : AmoledTheme.hexToColor(
            primaryColorHex,
            fallback: AmoledTheme.accentPresets[accentName] ??
                AmoledTheme.accentPresets.values.first,
          );
    final secondary = useDailyPair
        ? dailySecondary
        : AmoledTheme.hexToColor(secondaryColorHex, fallback: primary);
    return AmoledTheme(
      accentColor: primary,
      secondaryAccent: secondary,
      dimOpacity: dimOpacity.clamp(0.25, 1.0),
      fontFamily: fontFamily,
      alignment: clockAlignment,
    );
  }

  /// Resolves the effective AmoledTheme for a specific clock face ID.
  AmoledTheme resolveThemeForFace(String faceId, {DateTime? now}) {
    final base = toTheme(now: now);
    final override = faceOverrides[faceId];
    if (override == null || !override.enabled) return base;
    return AmoledTheme(
      accentColor: override.primaryHex != null
          ? AmoledTheme.hexToColor(override.primaryHex!,
              fallback: base.accentColor)
          : base.accentColor,
      secondaryAccent: override.secondaryHex != null
          ? AmoledTheme.hexToColor(override.secondaryHex!,
              fallback: base.secondaryAccent)
          : base.secondaryAccent,
      dimOpacity: base.dimOpacity,
      fontFamily: override.fontFamily ?? base.fontFamily,
      alignment: override.alignment ?? base.alignment,
    );
  }
}

/// Offline-only persistence wrapper backed by SharedPreferences.
class DockPreferences {
  static const _kIs24Hour = 'clock_is_24h';
  static const _kShowSeconds = 'clock_show_seconds';
  static const _kClockFaceIndex = 'clock_face_index';
  static const _kAccentName = 'theme_accent_name';
  static const _kPrimaryHex = 'theme_primary_hex';
  static const _kSecondaryHex = 'theme_secondary_hex';
  static const _kDailyColorRefresh = 'theme_daily_color_refresh';
  static const _kLastDailyColorDate = 'theme_last_daily_color_date';
  static const _kFontFamily = 'theme_font_family';
  static const _kClockAlignment = 'clock_alignment';
  static const _kFaceOverrides = 'face_overrides_json';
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
  static const _kTempUnit = 'weather_temp_unit';
  static const _kInfiniteScroll = 'page_infinite_scroll';
  static const _kAutoSwipeSec = 'page_auto_swipe_sec';
  static const _kHomePageIds = 'home_page_ids';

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

    final alignName = prefs.getString(_kClockAlignment);
    final clockAlignment = ClockAlignment.values.firstWhere(
      (v) => v.name == alignName,
      orElse: () => ClockAlignment.center,
    );

    final overridesRaw = prefs.getString(_kFaceOverrides);
    final overrides = <String, FaceOverride>{};
    if (overridesRaw != null && overridesRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(overridesRaw) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          overrides[entry.key] =
              FaceOverride.fromJson(entry.value as Map<String, dynamic>);
        }
      } catch (_) {}
    }

    final savedAccentName = prefs.getString(_kAccentName) ?? 'Pure White';
    final fallbackPrimaryHex = AmoledTheme.colorToHex(
      AmoledTheme.accentPresets[savedAccentName] ??
          AmoledTheme.accentPresets.values.first,
    );

    return DockSettings(
      is24Hour: prefs.getBool(_kIs24Hour) ?? false,
      showSeconds: prefs.getBool(_kShowSeconds) ?? false,
      clockFaceIndex: prefs.getInt(_kClockFaceIndex) ?? 0,
      accentName: savedAccentName,
      primaryColorHex: prefs.getString(_kPrimaryHex) ?? fallbackPrimaryHex,
      secondaryColorHex: prefs.getString(_kSecondaryHex) ?? '#A0A0A0',
      dailyColorRefresh: prefs.getBool(_kDailyColorRefresh) ?? false,
      lastDailyColorDate: prefs.getString(_kLastDailyColorDate),
      fontFamily: prefs.getString(_kFontFamily),
      clockAlignment: clockAlignment,
      faceOverrides: overrides,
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
      tempUnit: prefs.getString(_kTempUnit) ?? 'C',
      infiniteScrollEnabled: prefs.getBool(_kInfiniteScroll) ?? false,
      autoSwipeIntervalSec: prefs.getInt(_kAutoSwipeSec) ?? 0,
      homePageIds: prefs.getStringList(_kHomePageIds) != null
          ? HomePageRegistry.sanitizePageIds(prefs.getStringList(_kHomePageIds))
          : null,
    );
  }

  Future<void> save(DockSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final overridesMap = settings.faceOverrides.map(
      (key, value) => MapEntry(key, value.toJson()),
    );
    await Future.wait([
      prefs.setBool(_kIs24Hour, settings.is24Hour),
      prefs.setBool(_kShowSeconds, settings.showSeconds),
      prefs.setInt(_kClockFaceIndex, settings.clockFaceIndex),
      prefs.setString(_kAccentName, settings.accentName),
      prefs.setString(_kPrimaryHex, settings.primaryColorHex),
      prefs.setString(_kSecondaryHex, settings.secondaryColorHex),
      prefs.setBool(_kDailyColorRefresh, settings.dailyColorRefresh),
      if (settings.lastDailyColorDate != null)
        prefs.setString(_kLastDailyColorDate, settings.lastDailyColorDate!)
      else
        prefs.remove(_kLastDailyColorDate),
      if (settings.fontFamily != null)
        prefs.setString(_kFontFamily, settings.fontFamily!)
      else
        prefs.remove(_kFontFamily),
      prefs.setString(_kClockAlignment, settings.clockAlignment.name),
      prefs.setString(_kFaceOverrides, jsonEncode(overridesMap)),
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
      prefs.setString(_kTempUnit, settings.tempUnit),
      prefs.setBool(_kInfiniteScroll, settings.infiniteScrollEnabled),
      prefs.setInt(_kAutoSwipeSec, settings.autoSwipeIntervalSec),
      if (settings.homePageIds != null)
        prefs.setStringList(
          _kHomePageIds,
          HomePageRegistry.sanitizePageIds(settings.homePageIds),
        ),
    ]);
  }
}
