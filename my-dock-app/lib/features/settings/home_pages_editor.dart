import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/storage/dock_preferences.dart';
import '../../core/theme/studio_surface_theme.dart';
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
    Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        opaque: false,
        barrierDismissible: true,
        barrierLabel: 'Pick page face',
        barrierColor: Colors.black.withValues(alpha: 0.78),
        transitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
        reverseTransitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 150),
        pageBuilder: (dialogContext, animation, secondaryAnimation) {
          return _FaceGridPickerDialog(
            initialPages: pages,
            initialPageIndex: initialPageIndex,
            settings: settings,
            onAssignFace: (pageIndex, faceId) {
              // Use the dialog's `pages` snapshot instead of `this.settings`,
              // because `_addPage` calls `_openPicker` before the parent rebuilds.
              final updated = List<String>.from(pages);
              if (pageIndex >= 0 && pageIndex < updated.length) {
                updated[pageIndex] = faceId;
                _updatePages(updated);
              }
            },
            onAnimate: onAnimate,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = settings.resolvedHomePageIds;
    final activePage = settings.clockFaceIndex.clamp(0, pages.length - 1);
    final theme = settings.toTheme();
    final surface = StudioSurfaceTheme.fromAmoled(theme, context);

    final wrapGrid = Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (var index = 0; index < pages.length; index++)
          DragTarget<int>(
            key: ValueKey('editor_page_${index}_${pages[index]}'),
            onWillAcceptWithDetails: (details) => details.data != index,
            onAcceptWithDetails: (details) =>
                _reorderPages(details.data, index),
            builder: (context, candidateData, rejectedData) {
              final isDropTarget = candidateData.isNotEmpty;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: isDropTarget
                      ? Border.all(color: surface.activeBorder, width: 1.5)
                      : null,
                ),
                child: _PageOverviewCard(
                  pageIndex: index,
                  totalPages: pages.length,
                  isActive: index == activePage,
                  pageId: pages[index],
                  settings: settings,
                  surface: surface,
                  onLongPress: () {
                    HapticFeedback.mediumImpact();
                    _openPicker(context, pages, index);
                  },
                  onRemove: pages.length > 1 ? () => _removePage(index) : null,
                ),
              );
            },
          ),
        _AddPageCard(
          surface: surface,
          onTap: () => _addPage(context),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'Home Pages (${pages.length})',
                  style: TextStyle(
                    color: surface.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: surface.activeFill,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: surface.activeBorder),
                  ),
                  child: Text(
                    'Page ${activePage + 1} / ${pages.length}',
                    style: TextStyle(
                      color: surface.activeForeground,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Press & hold a page to pick face',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: surface.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (constraints.hasBoundedHeight)
              Expanded(
                child: SingleChildScrollView(
                  child: wrapGrid,
                ),
              )
            else
              wrapGrid,
          ],
        );
      },
    );
  }
}

class _PageOverviewCard extends StatefulWidget {
  final int pageIndex;
  final int totalPages;
  final bool isActive;
  final String pageId;
  final DockSettings settings;
  final StudioSurfaceTheme surface;
  final VoidCallback onLongPress;
  final VoidCallback? onRemove;

  const _PageOverviewCard({
    required this.pageIndex,
    required this.totalPages,
    required this.isActive,
    required this.pageId,
    required this.settings,
    required this.surface,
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
      onTapDown: (_) => setState(() => _scale = 0.97),
      onTapCancel: () => setState(() => _scale = 1.0),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onLongPressStart: (_) => setState(() => _scale = 0.97),
      onLongPressEnd: (_) => setState(() => _scale = 1.0),
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _scale,
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          width: 154,
          height: 184,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: widget.surface.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.isActive
                  ? widget.surface.activeBorder
                  : widget.surface.cardBorder,
              width: widget.isActive ? 1.4 : 1.0,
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
                      color: widget.surface.accent,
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
                            ? widget.surface.textSecondary
                            : widget.surface.textSecondary.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: widget.surface.previewBezel,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: widget.surface.cardBorder),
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
                style: TextStyle(
                  color: widget.surface.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Draggable<int>(
                  data: widget.pageIndex,
                  onDragStarted: () => HapticFeedback.mediumImpact(),
                  feedback: Material(
                    color: Colors.transparent,
                    child: Opacity(
                      opacity: 0.9,
                      child: Container(
                        width: 154,
                        height: 184,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: widget.surface.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: widget.surface.activeBorder,
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Page ${widget.pageIndex + 1} · $label',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: widget.surface.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.4,
                    child: _buildDragHandle(),
                  ),
                  child: _buildDragHandle(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Tooltip(
      message: 'Drag to reorder page ${widget.pageIndex + 1}',
      child: Container(
        key: ValueKey('drag_handle_${widget.pageIndex}'),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 3,
        ),
        decoration: BoxDecoration(
          color: widget.surface.track,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Transform.rotate(
          angle: math.pi / 2,
          child: Icon(
            Icons.drag_indicator_rounded,
            size: 16,
            color: widget.surface.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _AddPageCard extends StatelessWidget {
  final StudioSurfaceTheme surface;
  final VoidCallback onTap;

  const _AddPageCard({
    required this.surface,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 154,
        height: 184,
        decoration: BoxDecoration(
          color: surface.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: surface.activeBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: surface.activeFill,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add_rounded,
                color: surface.activeForeground,
                size: 22,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add Page',
              style: TextStyle(
                color: surface.accent,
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
    final surface = StudioSurfaceTheme.fromAmoled(theme, context);
    final selectableIds = HomePageRegistry.allSelectableIds;

    final size = MediaQuery.sizeOf(context);
    final compactHeight = size.height < 420;
    final crossAxisCount = size.width > 680 ? 3 : 2;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: size.width * (compactHeight ? 0.92 : 0.86),
          height: size.height * (compactHeight ? 0.90 : 0.84),
          decoration: BoxDecoration(
            color: surface.rail,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: surface.cardBorder),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
                child: Row(
                  children: [
                    Text(
                      'Page ${_currentPage + 1} of ${_pages.length}',
                      style: TextStyle(
                        color: surface.accent,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (_pages.length > 1)
                      Expanded(
                        child: Text(
                          '‹ Swipe left / right for other pages ›',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: surface.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    IconButton(
                      tooltip: 'Close picker',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 20),
                      color: surface.textPrimary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Container(height: 1, color: surface.cardBorder),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollStartNotification ||
                        notification is ScrollUpdateNotification) {
                      widget.onAnimate?.call();
                    }
                    return false;
                  },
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
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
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
                          surface: surface,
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
  final StudioSurfaceTheme surface;
  final VoidCallback onTap;

  const _FaceGridTile({
    required this.pageId,
    required this.isSelected,
    required this.settings,
    required this.surface,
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
          color: isSelected ? surface.activeFill : surface.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? surface.activeBorder : surface.cardBorder,
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: surface.previewBezel,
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
                color: isSelected
                    ? surface.activeForeground
                    : surface.textPrimary,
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
