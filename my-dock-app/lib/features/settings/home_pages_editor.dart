import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/storage/dock_preferences.dart';
import '../../core/theme/amoled_theme.dart';
import '../clock/clock_face_registry.dart';

/// Android-Launcher-style Home Pages Editor.
/// Users can add/remove/reorder pages and press-and-hold any page card to
/// open the swipeable Visual Grid Picker with live mini clock previews.
class HomePagesEditor extends StatelessWidget {
  final DockSettings settings;
  final ValueChanged<DockSettings> onChanged;
  final VoidCallback? onAnimate;

  const HomePagesEditor({
    super.key,
    required this.settings,
    required this.onChanged,
    this.onAnimate,
  });

  void _updatePages(List<String> nextPages) {
    final sanitized = HomePageRegistry.sanitizePageIds(nextPages);
    final clampedIndex = settings.clockFaceIndex.clamp(0, sanitized.length - 1);
    onChanged(
      settings.copyWith(
        homePageIds: sanitized,
        clockFaceIndex: clampedIndex,
      ),
    );
  }

  void _reorderPages(int oldIndex, int newIndex) {
    final list = List<String>.from(settings.resolvedHomePageIds);
    if (oldIndex < 0 || oldIndex >= list.length) return;
    final target = newIndex.clamp(0, list.length - 1);
    if (target == oldIndex) return;
    final item = list.removeAt(oldIndex);
    list.insert(target, item);
    HapticFeedback.selectionClick();
    onAnimate?.call();
    _updatePages(list);
  }

  void _removePage(int index) {
    final list = List<String>.from(settings.resolvedHomePageIds);
    if (list.length <= 1) return;
    list.removeAt(index);
    HapticFeedback.lightImpact();
    onAnimate?.call();
    _updatePages(list);
  }

  void _addPage(BuildContext context) {
    final list = List<String>.from(settings.resolvedHomePageIds)
      ..add(HomePageRegistry.fallbackClockId);
    HapticFeedback.selectionClick();
    onAnimate?.call();
    _updatePages(list);
    _openPicker(context, list, list.length - 1);
  }

  void _openPicker(
    BuildContext context,
    List<String> pages,
    int initialPageIndex,
  ) {
    onAnimate?.call();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Pick page face',
      barrierColor: Colors.black.withValues(alpha: 0.78),
      transitionDuration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return _FaceGridPickerDialog(
          initialPages: pages,
          initialPageIndex: initialPageIndex,
          settings: settings,
          onAssignFace: (pageIndex, faceId) {
            final updated = List<String>.from(settings.resolvedHomePageIds);
            if (pageIndex >= 0 && pageIndex < updated.length) {
              updated[pageIndex] = faceId;
              _updatePages(updated);
            }
          },
          onAnimate: onAnimate,
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        if (reduceMotion) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: const Cubic(0.23, 1.0, 0.32, 1.0),
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = settings.resolvedHomePageIds;
    final theme = settings.toTheme();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Home Pages (${pages.length})',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              'Press & hold a page to pick face',
              style: TextStyle(
                color: theme.effectivePrimary.withValues(alpha: 0.85),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 196,
          child: ReorderableListView.builder(
            scrollDirection: Axis.horizontal,
            buildDefaultDragHandles: false,
            onReorderStart: (_) {
              HapticFeedback.mediumImpact();
              onAnimate?.call();
            },
            onReorderItem: _reorderPages,
            proxyDecorator: (child, index, animation) {
              return AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  final t = Curves.easeOut.transform(animation.value);
                  return Transform.scale(
                    scale: 1.0 + 0.05 * t,
                    child: Material(
                      color: Colors.transparent,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  theme.effectivePrimary.withValues(alpha: 0.25 * t),
                              blurRadius: 16,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: child,
                      ),
                    ),
                  );
                },
                child: child,
              );
            },
            footer: _AddPageCard(
              accentColor: theme.effectivePrimary,
              onTap: () => _addPage(context),
            ),
            itemCount: pages.length,
            itemBuilder: (context, index) {
              final pageId = pages[index];
              return Padding(
                key: ValueKey('editor_page_${index}_$pageId'),
                padding: const EdgeInsets.only(right: 12),
                child: _PageOverviewCard(
                  pageIndex: index,
                  totalPages: pages.length,
                  pageId: pageId,
                  settings: settings,
                  theme: theme,
                  onLongPress: () {
                    HapticFeedback.mediumImpact();
                    _openPicker(context, pages, index);
                  },
                  onRemove:
                      pages.length > 1 ? () => _removePage(index) : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PageOverviewCard extends StatefulWidget {
  final int pageIndex;
  final int totalPages;
  final String pageId;
  final DockSettings settings;
  final AmoledTheme theme;
  final VoidCallback onLongPress;
  final VoidCallback? onRemove;

  const _PageOverviewCard({
    required this.pageIndex,
    required this.totalPages,
    required this.pageId,
    required this.settings,
    required this.theme,
    required this.onLongPress,
    this.onRemove,
  });

  @override
  State<_PageOverviewCard> createState() => _PageOverviewCardState();
}

class _PageOverviewCardState extends State<_PageOverviewCard> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final label = HomePageRegistry.displayNameForPage(widget.pageId);

    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.96),
      onTapCancel: () => setState(() => _scale = 1.0),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onLongPressStart: (_) => setState(() => _scale = 1.03),
      onLongPressEnd: (_) => setState(() => _scale = 1.0),
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _scale,
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          width: 154,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'Page ${widget.pageIndex + 1}',
                    style: TextStyle(
                      color: widget.theme.effectivePrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: widget.onRemove,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: widget.onRemove != null
                            ? Colors.white.withValues(alpha: 0.65)
                            : Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AmoledTheme.canvasBlack,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: _MiniPageThumbnail(
                    pageId: widget.pageId,
                    settings: widget.settings,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: ReorderableDragStartListener(
                  index: widget.pageIndex,
                  child: Tooltip(
                    message: 'Drag to reorder page ${widget.pageIndex + 1}',
                    child: Container(
                      key: ValueKey('drag_handle_${widget.pageIndex}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Transform.rotate(
                        angle: math.pi / 2,
                        child: Icon(
                          Icons.drag_indicator_rounded,
                          size: 16,
                          color: Colors.white.withValues(alpha: 0.65),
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
    );
  }
}

class _AddPageCard extends StatelessWidget {
  final Color accentColor;
  final VoidCallback onTap;

  const _AddPageCard({
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 106,
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.48),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add_rounded, color: accentColor, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              'Add Page',
              style: TextStyle(
                color: accentColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Swipeable Visual Grid Picker: swipe left/right between Pages, 1 tap picks
/// any clock face or tool with live mini clock previews.
class _FaceGridPickerDialog extends StatefulWidget {
  final List<String> initialPages;
  final int initialPageIndex;
  final DockSettings settings;
  final void Function(int pageIndex, String faceId) onAssignFace;
  final VoidCallback? onAnimate;

  const _FaceGridPickerDialog({
    required this.initialPages,
    required this.initialPageIndex,
    required this.settings,
    required this.onAssignFace,
    this.onAnimate,
  });

  @override
  State<_FaceGridPickerDialog> createState() => _FaceGridPickerDialogState();
}

class _FaceGridPickerDialogState extends State<_FaceGridPickerDialog> {
  late final PageController _pageController;
  late List<String> _pages;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _pages = List<String>.from(widget.initialPages);
    _currentPage = widget.initialPageIndex.clamp(0, _pages.length - 1);
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.settings.toTheme();
    final selectableIds = HomePageRegistry.allSelectableIds;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: MediaQuery.sizeOf(context).width * 0.86,
          height: MediaQuery.sizeOf(context).height * 0.84,
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
                child: Row(
                  children: [
                    Text(
                      'Page ${_currentPage + 1} of ${_pages.length}',
                      style: TextStyle(
                        color: theme.effectivePrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (_pages.length > 1)
                      Text(
                        '‹ Swipe left / right for other pages ›',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontSize: 12,
                        ),
                      ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Close picker',
                      icon: const Icon(Icons.close_rounded, size: 20),
                      color: Colors.white.withValues(alpha: 0.78),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Container(
                height: 1,
                color: Colors.white.withValues(alpha: 0.1),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    widget.onAnimate?.call();
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, pageIdx) {
                    final selectedId = _pages[pageIdx];
                    return GridView.builder(
                      padding: const EdgeInsets.all(14),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.55,
                      ),
                      itemCount: selectableIds.length,
                      itemBuilder: (context, tileIdx) {
                        final id = selectableIds[tileIdx];
                        final isSelected = id == selectedId;
                        return _FaceGridTile(
                          pageId: id,
                          isSelected: isSelected,
                          settings: widget.settings,
                          accentColor: theme.effectivePrimary,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            widget.onAnimate?.call();
                            setState(() => _pages[pageIdx] = id);
                            widget.onAssignFace(pageIdx, id);
                            Navigator.of(context).pop();
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaceGridTile extends StatelessWidget {
  final String pageId;
  final bool isSelected;
  final DockSettings settings;
  final Color accentColor;
  final VoidCallback onTap;

  const _FaceGridTile({
    required this.pageId,
    required this.isSelected,
    required this.settings,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = HomePageRegistry.displayNameForPage(pageId);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.14)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? accentColor
                : Colors.white.withValues(alpha: 0.14),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AmoledTheme.canvasBlack,
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(4),
                child: _MiniPageThumbnail(
                  pageId: pageId,
                  settings: settings,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSelected ? accentColor : Colors.white,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders a static, RepaintBoundary-cached live preview for any clock face
/// or tool page without spawning background timers or telemetry polls.
class _MiniPageThumbnail extends StatelessWidget {
  final String pageId;
  final DockSettings settings;

  const _MiniPageThumbnail({
    required this.pageId,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = settings.resolveThemeForFace(pageId);

    Widget child;
    if (pageId == HomePageRegistry.focusPageId) {
      child = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            color: theme.effectivePrimary,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            '${settings.pomodoroWorkMin}:00',
            style: TextStyle(
              color: theme.effectivePrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    } else if (pageId == HomePageRegistry.standbyPageId) {
      child = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 24,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: theme.effectivePrimary.withValues(alpha: 0.7),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              '10:09',
              style: TextStyle(
                color: theme.effectivePrimary,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Container(
            width: 34,
            height: 24,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: theme.effectiveSecondary.withValues(alpha: 0.7),
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.wb_sunny_outlined,
              color: theme.effectiveSecondary,
              size: 11,
            ),
          ),
        ],
      );
    } else if (pageId == 'performance_stats') {
      child = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '10:09',
            style: TextStyle(
              color: theme.effectivePrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'FPS 60 · RAM · STO',
            style: TextStyle(
              color: theme.effectiveSecondary,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
            ),
          ),
        ],
      );
    } else {
      final descriptor = ClockFaceRegistry.byId(pageId) ??
          ClockFaceRegistry.faces.first;
      child = SizedBox(
        width: 380,
        height: 175,
        child: Center(
          child: descriptor.builder(
            theme,
            settings.is24Hour,
            false,
            weatherEnabled: settings.weatherEnabled,
            weatherCity: settings.weatherCity,
            tempUnit: settings.tempUnit,
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: FittedBox(
            fit: BoxFit.contain,
            child: child,
          ),
        ),
      ),
    );
  }
}
