import 'dart:async';
import 'package:flutter/services.dart';

/// Controls Android display refresh rate via the `com.dockwaala/display`
/// platform channel: boosts to max supported Hz on interaction/animation and
/// drops to the lowest supported hardware mode after [cooldown] of inactivity.
class DisplayModeController {
  static const MethodChannel _channel = MethodChannel('com.dockwaala/display');

  final Duration cooldown;
  bool enabled;
  bool _isHighRefresh = false;
  Timer? _idleTimer;

  DisplayModeController({
    this.enabled = true,
    this.cooldown = const Duration(seconds: 3),
  });

  bool get isHighRefresh => _isHighRefresh;

  void setEnabled(bool enabled) {
    if (this.enabled == enabled) return;
    this.enabled = enabled;
    _idleTimer?.cancel();
    _isHighRefresh = false;
    _sendMode('auto');
  }

  /// Switches to max supported refresh rate and resets the idle cooldown timer.
  void boost() {
    if (!enabled) return;
    if (!_isHighRefresh) {
      _isHighRefresh = true;
      _sendMode('high');
    }
    _idleTimer?.cancel();
    _idleTimer = Timer(cooldown, () {
      if (!enabled) return;
      _isHighRefresh = false;
      _sendMode('auto');
    });
  }

  Future<void> applyInitialMode() async {
    _isHighRefresh = false;
    await _sendMode('auto');
  }

  Future<void> _sendMode(String mode) async {
    try {
      await _channel.invokeMethod<void>('setRefreshMode', {'mode': mode});
    } catch (_) {
      // Ignore on non-Android platforms or unmocked widget tests.
    }
  }

  void dispose() {
    _idleTimer?.cancel();
    _idleTimer = null;
  }
}
