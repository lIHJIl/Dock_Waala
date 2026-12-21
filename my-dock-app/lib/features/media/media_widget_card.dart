import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'media_controller.dart';

/// AMOLED-safe media playback card for the StandBy split-screen view.
class MediaWidgetCard extends StatefulWidget {
  final AmoledTheme theme;
  final MediaControllerBridge? bridge;

  const MediaWidgetCard({
    super.key,
    required this.theme,
    this.bridge,
  });

  @override
  State<MediaWidgetCard> createState() => _MediaWidgetCardState();
}

class _MediaWidgetCardState extends State<MediaWidgetCard> {
  late final MediaControllerBridge _bridge;
  Timer? _poller;
  bool _hasPermission = false;
  MediaPlaybackInfo? _info;

  @override
  void initState() {
    super.initState();
    _bridge = widget.bridge ?? MediaControllerBridge();
    _refresh();
    _poller = Timer.periodic(const Duration(seconds: 2), (_) => _refresh());
  }

  Future<void> _refresh() async {
    final granted = await _bridge.isPermissionGranted();
    MediaPlaybackInfo? info;
    if (granted) {
      info = await _bridge.getPlaybackState();
    }
    if (!mounted) return;
    final changed = granted != _hasPermission ||
        info?.title != _info?.title ||
        info?.artist != _info?.artist ||
        info?.isPlaying != _info?.isPlaying;
    if (!changed) return;
    setState(() {
      _hasPermission = granted;
      _info = info;
    });
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.theme.hairlineBorder),
      ),
      child: !_hasPermission
          ? InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _bridge.openPermissionSettings,
              child: Row(
                children: [
                  Icon(
                    Icons.music_note_rounded,
                    color: widget.theme.subtleText,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Media Controls',
                          style: TextStyle(
                            color: widget.theme.effectiveAccent,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Tap to grant Notification Access',
                          style: TextStyle(
                            color: widget.theme.subtleText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: widget.theme.subtleText,
                  ),
                ],
              ),
            )
          : Row(
              children: [
                Icon(
                  Icons.graphic_eq_rounded,
                  color: _info?.isPlaying == true
                      ? widget.theme.effectiveAccent
                      : widget.theme.subtleText,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _info?.title ?? 'No Active Media',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: widget.theme.effectiveAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _info?.artist ?? 'Start playing audio',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: widget.theme.subtleText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Previous Track',
                  icon: Icon(
                    Icons.skip_previous_rounded,
                    color: _info != null
                        ? widget.theme.subtleText
                        : widget.theme.subtleText.withValues(alpha: 0.35),
                    size: 20,
                  ),
                  onPressed: _info == null
                      ? null
                      : () async {
                          await _bridge.previous();
                          await _refresh();
                        },
                ),
                IconButton(
                  tooltip: 'Play or Pause',
                  icon: Icon(
                    _info?.isPlaying == true
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: _info != null
                        ? widget.theme.effectiveAccent
                        : widget.theme.subtleText.withValues(alpha: 0.35),
                    size: 24,
                  ),
                  onPressed: _info == null
                      ? null
                      : () async {
                          await _bridge.playPause();
                          await _refresh();
                        },
                ),
                IconButton(
                  tooltip: 'Next Track',
                  icon: Icon(
                    Icons.skip_next_rounded,
                    color: _info != null
                        ? widget.theme.subtleText
                        : widget.theme.subtleText.withValues(alpha: 0.35),
                    size: 20,
                  ),
                  onPressed: _info == null
                      ? null
                      : () async {
                          await _bridge.next();
                          await _refresh();
                        },
                ),
              ],
            ),
    );
  }
}
