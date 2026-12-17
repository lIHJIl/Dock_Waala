import 'package:flutter/services.dart';

class MediaPlaybackInfo {
  final String title;
  final String artist;
  final bool isPlaying;

  const MediaPlaybackInfo({
    required this.title,
    required this.artist,
    required this.isPlaying,
  });
}

/// Platform-channel bridge to Android MediaSessionManager via MainActivity.
class MediaControllerBridge {
  static const MethodChannel _channel = MethodChannel('com.dockwaala/media');

  Future<bool> isPermissionGranted() async {
    try {
      final granted = await _channel.invokeMethod<bool>('isPermissionGranted');
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> openPermissionSettings() async {
    try {
      await _channel.invokeMethod<void>('openPermissionSettings');
    } catch (_) {}
  }

  Future<MediaPlaybackInfo?> getPlaybackState() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getPlaybackState',
      );
      if (raw == null) return null;
      return MediaPlaybackInfo(
        title: (raw['title'] as String?) ?? 'Unknown Title',
        artist: (raw['artist'] as String?) ?? 'Unknown Artist',
        isPlaying: (raw['isPlaying'] as bool?) ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> playPause() async {
    try {
      await _channel.invokeMethod<void>('playPause');
    } catch (_) {}
  }

  Future<void> next() async {
    try {
      await _channel.invokeMethod<void>('next');
    } catch (_) {}
  }

  Future<void> previous() async {
    try {
      await _channel.invokeMethod<void>('previous');
    } catch (_) {}
  }
}
