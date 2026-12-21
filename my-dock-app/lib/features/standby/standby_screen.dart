import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/display/display_mode_controller.dart';
import '../../core/storage/dock_preferences.dart';
import '../../core/theme/amoled_theme.dart';
import '../../core/theme/studio_surface_theme.dart';
import '../../core/widgets/oled_burn_in_grid.dart';
import '../../core/widgets/oled_burn_in_guard.dart';
import '../battery/battery_pill.dart';
import '../clock/clock_face_registry.dart';
import '../pomodoro/pomodoro_controller.dart';
import '../pomodoro/pomodoro_ring.dart';
import '../settings/customization_studio.dart';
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
  List<String> get _pages => _settings.resolvedHomePageIds;
  int get _pageCount => _pages.length;
  int get _pomodoroPageIndex => _pages.indexOf(HomePageRegistry.focusPageId);
  int get _splitScreenPageIndex =>
      _pages.indexOf(HomePageRegistry.standbyPageId);
  static const int _infiniteMultiplier = 1000;

  late final DockPreferences _preferences;
  late DockSettings _settings;
  late PageController _pageController;
  late final PomodoroController _pomodoroController;
  late final DisplayModeController _displayController;

  bool _toolbarVisible = false;
  bool _dotsVisible = false;
  Timer? _hideToolbarTimer;
  Timer? _hideDotsTimer;
  Timer? _autoSwipeTimer;

  int get _initialVirtualPage {
    final real = _settings.clockFaceIndex.clamp(0, _pageCount - 1);
    return (_settings.infiniteScrollEnabled && _pageCount > 1)
        ? (_infiniteMultiplier ~/ 2) * _pageCount + real
        : real;
  }

  int _realIndex(int virtualIndex) => virtualIndex % _pageCount;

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
    _pageController = PageController(initialPage: _initialVirtualPage);
    _displayController = DisplayModeController(
      enabled: _settings.adaptiveRefreshEnabled,
    );
    _displayController.applyInitialMode();
    _syncAutoSwipeTimer();
    _enterStandbyMode();
    if (widget.initialSettings == null) {
      _loadSavedSettings();
    }
  }

  Future<void> _loadSavedSettings() async {
    try {
      final loaded = await _preferences.load();
      if (!mounted) return;
      final prevInfinite = _settings.infiniteScrollEnabled;
      final prevPageCount = _pageCount;
      setState(() => _settings = loaded);
      if (prevInfinite != loaded.infiniteScrollEnabled ||
          prevPageCount != _pageCount) {
        _rebuildPageController(loaded.clockFaceIndex);
      } else if (_pageController.hasClients) {
        final target = loaded.infiniteScrollEnabled && _pageCount > 1
            ? (_infiniteMultiplier ~/ 2) * _pageCount +
                loaded.clockFaceIndex.clamp(0, _pageCount - 1)
            : loaded.clockFaceIndex.clamp(0, _pageCount - 1);
        _pageController.jumpToPage(target);
      }
      _displayController.setEnabled(loaded.adaptiveRefreshEnabled);
      _pomodoroController.updateConfig(
        workMin: loaded.pomodoroWorkMin,
        shortBreakMin: loaded.pomodoroShortBreakMin,
        longBreakMin: loaded.pomodoroLongBreakMin,
        dailyTarget: loaded.pomodoroDailyTarget,
        completedToday: loaded.pomodoroCompletedToday,
      );
      _syncAutoSwipeTimer();
    } catch (_) {}
  }

  void _rebuildPageController(int realIndex) {
    final oldController = _pageController;
    final clamped = realIndex.clamp(0, _pageCount - 1);
    _pageController = PageController(
      initialPage: _settings.infiniteScrollEnabled && _pageCount > 1
          ? (_infiniteMultiplier ~/ 2) * _pageCount + clamped
          : clamped,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      oldController.dispose();
    });
  }

  void _syncAutoSwipeTimer() {
    _autoSwipeTimer?.cancel();
    _autoSwipeTimer = null;
    if (_settings.autoSwipeIntervalSec <= 0 || _pageCount <= 1) return;

    _autoSwipeTimer = Timer.periodic(
      Duration(seconds: _settings.autoSwipeIntervalSec),
      (_) {
        if (!mounted || !_pageController.hasClients) return;
        _displayController.boost();
        if (_settings.infiniteScrollEnabled) {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOutCubic,
          );
        } else {
          final next = (_settings.clockFaceIndex + 1) % _pageCount;
          _pageController.animateToPage(
            next,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOutCubic,
          );
        }
      },
    );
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

  void _toggleToolbar() {
    if (_toolbarVisible) {
      _displayController.boost();
      _hideToolbarTimer?.cancel();
      setState(() => _toolbarVisible = false);
    } else {
      _revealToolbar();
    }
  }

  void _showScrollDots({bool autoHide = true}) {
    _hideDotsTimer?.cancel();
    if (!_dotsVisible) {
      setState(() => _dotsVisible = true);
    }
    if (autoHide) {
      _hideDotsTimer = Timer(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() => _dotsVisible = false);
      });
    }
  }

  void _animateToRealPage(int targetRealIndex) {
    if (!_pageController.hasClients) return;
    _displayController.boost();
    _showScrollDots();
    final clamped = targetRealIndex.clamp(0, _pageCount - 1);
    if (_settings.infiniteScrollEnabled) {
      final currentVirtual =
          _pageController.page?.round() ?? _initialVirtualPage;
      final currentReal = _realIndex(currentVirtual);
      final delta = clamped - currentReal;
      _pageController.animateToPage(
        currentVirtual + delta,
        duration: const Duration(milliseconds: 260),
        curve: const Cubic(0.23, 1.0, 0.32, 1.0),
      );
    } else {
      _pageController.animateToPage(
        clamped,
        duration: const Duration(milliseconds: 260),
        curve: const Cubic(0.23, 1.0, 0.32, 1.0),
      );
    }
  }

  Future<void> _onSettingsChanged(DockSettings updated) async {
    final prevPageCount = _pageCount;
    final infiniteChanged =
        updated.infiniteScrollEnabled != _settings.infiniteScrollEnabled;
    final autoSwipeChanged =
        updated.autoSwipeIntervalSec != _settings.autoSwipeIntervalSec;
    final pagesChanged = prevPageCount != updated.resolvedHomePageIds.length;
    setState(() => _settings = updated);
    if (infiniteChanged || pagesChanged) {
      _rebuildPageController(updated.clockFaceIndex);
    }
    if (autoSwipeChanged || pagesChanged) {
      _syncAutoSwipeTimer();
    }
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

  void _openSettingsSheet({StudioTab initialTab = StudioTab.display}) {
    _displayController.boost();
    _hideToolbarTimer?.cancel();
    setState(() => _toolbarVisible = false);
    final activePageId =
        _pages[_settings.clockFaceIndex.clamp(0, _pages.length - 1)];
    final activeFaceId = HomePageRegistry.isToolPage(activePageId)
        ? HomePageRegistry.fallbackClockId
        : activePageId;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        transitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
        reverseTransitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
        pageBuilder: (_, _, _) => CustomizationStudio(
          initialSettings: _settings,
          activeFaceId: activeFaceId,
          initialTab: initialTab,
          onChanged: _onSettingsChanged,
          onAnimate: _displayController.boost,
        ),
        transitionsBuilder: (_, animation, _, child) {
          if (reduceMotion) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: const Cubic(0.23, 1.0, 0.32, 1.0),
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.98, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _toggleQuickDim() {
    final nextOpacity = _settings.dimOpacity > 0.5 ? 0.35 : 1.0;
    _onSettingsChanged(_settings.copyWith(dimOpacity: nextOpacity));
    _revealToolbar();
  }

  Widget _buildPageContent(int realIndex, AmoledTheme theme) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final focusScale = _toolbarVisible ? (0.72 / 0.90) : 1.0;
    final scaleDuration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 240);
    const scaleCurve = Cubic(0.23, 1.0, 0.32, 1.0);
    final pageId = _pages[realIndex.clamp(0, _pages.length - 1)];

    if (pageId == HomePageRegistry.focusPageId) {
      return Center(
        child: AnimatedScale(
          key: const ValueKey<String>('standby_focus_scale'),
          scale: focusScale,
          duration: scaleDuration,
          curve: scaleCurve,
          child: FractionallySizedBox(
            widthFactor: 0.90,
            heightFactor: 0.90,
            child: PomodoroRing(
              controller: _pomodoroController,
              theme: theme,
            ),
          ),
        ),
      );
    }
    if (pageId == HomePageRegistry.standbyPageId) {
      return Center(
        child: AnimatedScale(
          key: const ValueKey<String>('standby_focus_scale'),
          scale: focusScale,
          duration: scaleDuration,
          curve: scaleCurve,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            child: StandBySplitScreen(
              theme: theme,
              is24Hour: _settings.is24Hour,
              showSeconds: _settings.showSeconds,
              weatherEnabled: _settings.weatherEnabled,
              weatherCity: _settings.weatherCity,
              tempUnit: _settings.tempUnit,
              pomodoroController: _pomodoroController,
              onOpenWeatherSettings: () =>
                  _openSettingsSheet(initialTab: StudioTab.weather),
            ),
          ),
        ),
      );
    }

    final face = ClockFaceRegistry.byId(pageId) ?? ClockFaceRegistry.faces.first;
    final faceTheme = _settings.resolveThemeForFace(face.id);
    return Center(
      child: AnimatedScale(
        key: const ValueKey<String>('standby_focus_scale'),
        scale: focusScale,
        duration: scaleDuration,
        curve: scaleCurve,
        child: FractionallySizedBox(
          widthFactor: 0.90,
          heightFactor: 0.90,
          child: face.builder(
            faceTheme,
            _settings.is24Hour,
            _settings.showSeconds,
            weatherEnabled: _settings.weatherEnabled,
            weatherCity: _settings.weatherCity,
            tempUnit: _settings.tempUnit,
            onAnimate: _displayController.boost,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _hideToolbarTimer?.cancel();
    _hideDotsTimer?.cancel();
    _autoSwipeTimer?.cancel();
    _pageController.dispose();
    _pomodoroController.dispose();
    _displayController.dispose();
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _settings.toTheme();
    final surface = StudioSurfaceTheme.fromAmoled(theme, context);
    final itemCount = (_settings.infiniteScrollEnabled && _pageCount > 1)
        ? _pageCount * _infiniteMultiplier
        : _pageCount;

    return Scaffold(
      backgroundColor: AmoledTheme.canvasBlack,
      body: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _displayController.boost(),
        onPointerMove: (_) => _displayController.boost(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _toggleToolbar,
          onLongPress: () {
            HapticFeedback.mediumImpact();
            _openSettingsSheet(initialTab: StudioTab.pages);
          },
          child: SafeArea(
            child: SizedBox.expand(
              child: Stack(
                children: [
                  OledBurnInGuard(
                    enabled: _settings.burnInShiftEnabled,
                    shiftInterval:
                        Duration(seconds: _settings.burnInIntervalSec),
                    child: Stack(
                      children: [
                        NotificationListener<ScrollNotification>(
                          onNotification: (notification) {
                            if (notification is ScrollStartNotification ||
                                notification is ScrollUpdateNotification) {
                              _displayController.boost();
                              _showScrollDots(autoHide: false);
                            } else if (notification is ScrollEndNotification) {
                              _showScrollDots(autoHide: true);
                            }
                            return false;
                          },
                          child: PageView.builder(
                            key: ValueKey<String>(
                              '${_settings.infiniteScrollEnabled}_$_pageCount',
                            ),
                            controller: _pageController,
                            physics: _pageCount <= 1
                                ? const NeverScrollableScrollPhysics()
                                : const BouncingScrollPhysics(),
                            itemCount: itemCount,
                            onPageChanged: (virtualIndex) {
                              final real = _realIndex(virtualIndex);
                              _onSettingsChanged(
                                _settings.copyWith(clockFaceIndex: real),
                              );
                            },
                            itemBuilder: (context, index) {
                              final real = _realIndex(index);
                              final pageId = _pages[real];
                              final child = RepaintBoundary(
                                key: ValueKey<String>('home_page_${real}_$pageId'),
                                child: _buildPageContent(real, theme),
                              );
                              return AnimatedBuilder(
                                animation: _pageController,
                                child: child,
                                builder: (context, content) {
                                  double page = _initialVirtualPage.toDouble();
                                  if (_pageController.position.haveDimensions) {
                                    page = _pageController.page ?? page;
                                  }
                                  final distance = (page - index).abs().clamp(
                                        0.0,
                                        1.0,
                                      );
                                  if (distance < 0.001) return content!;
                                  final opacity = (1.0 - distance * 0.75).clamp(
                                    0.0,
                                    1.0,
                                  );
                                  final scale = 1.0 - (distance * 0.05);
                                  return Transform.scale(
                                    scale: scale,
                                    child: Opacity(
                                      opacity: opacity,
                                      child: content,
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        if (_pageCount > 1)
                          Positioned(
                            bottom: 20,
                            left: 24,
                            child: AnimatedOpacity(
                              key: const ValueKey<String>('page_dots_opacity'),
                              opacity:
                                  (_dotsVisible || _toolbarVisible) ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 240),
                              curve: const Cubic(0.23, 1.0, 0.32, 1.0),
                              child: IgnorePointer(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(_pageCount, (index) {
                                    final active =
                                        _settings.clockFaceIndex == index;
                                    return AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      curve: Curves.easeOut,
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
                    child: RepaintBoundary(
                      child: AnimatedScale(
                        scale: _toolbarVisible ? 1.0 : 0.96,
                        alignment: Alignment.topRight,
                        duration: const Duration(milliseconds: 200),
                        curve: const Cubic(0.23, 1.0, 0.32, 1.0),
                        child: AnimatedOpacity(
                          opacity: _toolbarVisible ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          curve: const Cubic(0.23, 1.0, 0.32, 1.0),
                          child: IgnorePointer(
                            ignoring: !_toolbarVisible,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: surface.card,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: surface.cardBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_splitScreenPageIndex >= 0)
                                    Semantics(
                                      selected: _settings.clockFaceIndex ==
                                          _splitScreenPageIndex,
                                      child: IconButton(
                                        tooltip: 'Split-Screen StandBy',
                                        constraints: const BoxConstraints(
                                          minWidth: 48,
                                          minHeight: 48,
                                        ),
                                        style: IconButton.styleFrom(
                                          backgroundColor:
                                              _settings.clockFaceIndex ==
                                                      _splitScreenPageIndex
                                                  ? surface.activeFill
                                                  : Colors.transparent,
                                        ),
                                        icon: Icon(
                                          Icons.view_column_outlined,
                                          color: _settings.clockFaceIndex ==
                                                  _splitScreenPageIndex
                                              ? surface.activeForeground
                                              : surface.textSecondary,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          HapticFeedback.selectionClick();
                                          _animateToRealPage(
                                              _splitScreenPageIndex);
                                          _revealToolbar();
                                        },
                                      ),
                                    ),
                                  if (_pomodoroPageIndex >= 0)
                                    Semantics(
                                      selected: _settings.clockFaceIndex ==
                                          _pomodoroPageIndex,
                                      child: IconButton(
                                        tooltip: 'Focus Timer',
                                        constraints: const BoxConstraints(
                                          minWidth: 48,
                                          minHeight: 48,
                                        ),
                                        style: IconButton.styleFrom(
                                          backgroundColor:
                                              _settings.clockFaceIndex ==
                                                      _pomodoroPageIndex
                                                  ? surface.activeFill
                                                  : Colors.transparent,
                                        ),
                                        icon: Icon(
                                          Icons.timer_outlined,
                                          color: _settings.clockFaceIndex ==
                                                  _pomodoroPageIndex
                                              ? surface.activeForeground
                                              : surface.textSecondary,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          HapticFeedback.selectionClick();
                                          _animateToRealPage(_pomodoroPageIndex);
                                          _revealToolbar();
                                        },
                                      ),
                                    ),
                                  IconButton(
                                    tooltip: 'Home Pages',
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    icon: Icon(
                                      Icons.view_carousel_rounded,
                                      color: surface.textSecondary,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      _openSettingsSheet(
                                        initialTab: StudioTab.pages,
                                      );
                                    },
                                  ),
                                  IconButton(
                                    tooltip: 'Quick Dim',
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    icon: AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      child: Icon(
                                        _settings.dimOpacity <= 0.5
                                            ? Icons.brightness_low_rounded
                                            : Icons.brightness_high_rounded,
                                        key: ValueKey<bool>(
                                          _settings.dimOpacity <= 0.5,
                                        ),
                                        color: surface.textSecondary,
                                        size: 20,
                                      ),
                                    ),
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      _toggleQuickDim();
                                    },
                                  ),
                                  IconButton(
                                    tooltip: 'Settings',
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    icon: Icon(
                                      Icons.tune_rounded,
                                      color: surface.accent,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      _openSettingsSheet();
                                    },
                                  ),
                                ],
                              ),
                            ),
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
