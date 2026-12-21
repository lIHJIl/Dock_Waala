import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/studio_surface_theme.dart';

/// Grouped Material 3 setting card with optional tracked uppercase eyebrow.
class StudioSectionCard extends StatelessWidget {
  final String? eyebrow;
  final StudioSurfaceTheme surface;
  final List<Widget> children;

  const StudioSectionCard({
    super.key,
    this.eyebrow,
    required this.surface,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Semantics(
            header: true,
            child: Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                eyebrow!.toUpperCase(),
                style: TextStyle(
                  color: surface.textSecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
        Container(
          decoration: BoxDecoration(
            color: surface.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: surface.cardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: surface.cardBorder.withValues(alpha: 0.55),
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Full-row accessible toggle with 10px icon badge, subtitle, and >=48dp target.
class StudioToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final StudioSurfaceTheme surface;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onAnimate;

  const StudioToggleRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.surface,
    required this.onChanged,
    this.onAnimate,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onAnimate?.call();
            onChanged(!value);
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                      child: Icon(icon, size: 18, color: surface.accent),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: surface.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: TextStyle(
                              color: surface.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ExcludeSemantics(
                    child: Switch(
                      value: value,
                      activeThumbColor: surface.activeForeground,
                      activeTrackColor: surface.activeFill,
                      onChanged: (next) {
                        HapticFeedback.selectionClick();
                        onAnimate?.call();
                        onChanged(next);
                      },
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

class StudioSegmentOption<T> {
  final T value;
  final String label;

  const StudioSegmentOption({
    required this.value,
    required this.label,
  });
}

/// Sliding `AnimatedAlign` segmented control (`180ms`, `Cubic(0.23, 1, 0.32, 1)`).
/// Binary (`<=2`) renders inline; `>2` options auto-stack full-width below title.
class StudioSegmentedRow<T> extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final T value;
  final List<StudioSegmentOption<T>> options;
  final StudioSurfaceTheme surface;
  final ValueChanged<T> onChanged;
  final VoidCallback? onAnimate;

  const StudioSegmentedRow({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.options,
    required this.surface,
    required this.onChanged,
    this.onAnimate,
  });

  @override
  Widget build(BuildContext context) {
    final inlineBinary = options.length <= 2;

    final track = _SegmentedTrack<T>(
      value: value,
      options: options,
      surface: surface,
      onChanged: (next) {
        HapticFeedback.selectionClick();
        onAnimate?.call();
        onChanged(next);
      },
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: inlineBinary
          ? Row(
              children: [
                if (icon != null) ...[
                  ExcludeSemantics(
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: surface.track,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 18, color: surface.accent),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: surface.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            color: surface.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(width: 132, child: track),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (icon != null) ...[
                      ExcludeSemantics(
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: surface.track,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(icon, size: 18, color: surface.accent),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: surface.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: TextStyle(
                                color: surface.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                track,
              ],
            ),
    );
  }
}

class _SegmentedTrack<T> extends StatelessWidget {
  final T value;
  final List<StudioSegmentOption<T>> options;
  final StudioSurfaceTheme surface;
  final ValueChanged<T> onChanged;

  const _SegmentedTrack({
    required this.value,
    required this.options,
    required this.surface,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final selectedIdx = options
        .indexWhere((o) => o.value == value)
        .clamp(0, options.length - 1);
    final denom = options.length > 1 ? options.length - 1 : 1;
    final alignX = options.length <= 1 ? 0.0 : -1.0 + (2.0 * selectedIdx / denom);

    return Container(
      height: 48,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: surface.track,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: Alignment(alignX, 0),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: const Cubic(0.23, 1.0, 0.32, 1.0),
            child: FractionallySizedBox(
              widthFactor: 1.0 / options.length,
              heightFactor: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: surface.activeFill,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: surface.activeBorder, width: 1),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (int i = 0; i < options.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == selectedIdx,
                    label: options[i].label,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => onChanged(options[i].value),
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                options[i].label,
                                maxLines: 1,
                                style: TextStyle(
                                  color: i == selectedIdx
                                      ? surface.activeForeground
                                      : surface.textSecondary,
                                  fontSize: 12.5,
                                  fontWeight: i == selectedIdx
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact slider card with tabular value pill and `onChangeEnd` persistence.
class StudioSliderCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String Function(double) formatValue;
  final StudioSurfaceTheme surface;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double> onChangeEnd;
  final VoidCallback? onAnimate;

  const StudioSliderCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.formatValue,
    required this.surface,
    this.onChanged,
    required this.onChangeEnd,
    this.onAnimate,
  });

  @override
  State<StudioSliderCard> createState() => _StudioSliderCardState();
}

class _StudioSliderCardState extends State<StudioSliderCard> {
  double? _draggingValue;

  @override
  void didUpdateWidget(covariant StudioSliderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && _draggingValue == null) {
      _draggingValue = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = (_draggingValue ?? widget.value).clamp(
      widget.min,
      widget.max,
    );
    final badgeText = widget.formatValue(current);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: widget.surface.track,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    widget.icon,
                    size: 18,
                    color: widget.surface.accent,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        color: widget.surface.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle!,
                        style: TextStyle(
                          color: widget.surface.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ExcludeSemantics(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: widget.surface.activeFill,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      color: widget.surface.activeForeground,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              activeTrackColor: widget.surface.accent,
              inactiveTrackColor: widget.surface.track,
              thumbColor: widget.surface.accent,
            ),
            child: Slider(
              min: widget.min,
              max: widget.max,
              divisions: widget.divisions,
              value: current,
              semanticFormatterCallback: widget.formatValue,
              onChanged: (v) {
                widget.onAnimate?.call();
                setState(() => _draggingValue = v);
                widget.onChanged?.call(v);
              },
              onChangeEnd: (v) {
                setState(() => _draggingValue = null);
                widget.onChangeEnd(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}
