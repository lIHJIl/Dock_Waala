import 'package:flutter/services.dart';

class DeviceStatsSnapshot {
  final double rxBytesPerSec;
  final double txBytesPerSec;
  final int ramUsedBytes;
  final int ramTotalBytes;
  final int storageUsedBytes;
  final int storageTotalBytes;
  final int batteryLevel;
  final double batteryTempC;
  final int batteryVoltageMv;
  final bool isCharging;
  final String deviceModel;
  final String androidVersion;

  const DeviceStatsSnapshot({
    required this.rxBytesPerSec,
    required this.txBytesPerSec,
    required this.ramUsedBytes,
    required this.ramTotalBytes,
    required this.storageUsedBytes,
    required this.storageTotalBytes,
    required this.batteryLevel,
    required this.batteryTempC,
    required this.batteryVoltageMv,
    required this.isCharging,
    required this.deviceModel,
    required this.androidVersion,
  });

  double get ramUsageFraction =>
      ramTotalBytes > 0 ? (ramUsedBytes / ramTotalBytes).clamp(0.0, 1.0) : 0.0;

  double get storageUsageFraction => storageTotalBytes > 0
      ? (storageUsedBytes / storageTotalBytes).clamp(0.0, 1.0)
      : 0.0;

  int get storageFreeBytes =>
      (storageTotalBytes - storageUsedBytes).clamp(0, storageTotalBytes);
}

String formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const kb = 1024;
  const mb = kb * 1024;
  const gb = mb * 1024;
  if (bytes >= gb) return '${(bytes / gb).toStringAsFixed(1)} GB';
  if (bytes >= mb) return '${(bytes / mb).toStringAsFixed(1)} MB';
  if (bytes >= kb) return '${(bytes / kb).toStringAsFixed(0)} KB';
  return '$bytes B';
}

String formatSpeed(double bytesPerSec) {
  if (bytesPerSec <= 0) return '0 B/s';
  const kb = 1024.0;
  const mb = kb * 1024.0;
  if (bytesPerSec >= mb) return '${(bytesPerSec / mb).toStringAsFixed(2)} MB/s';
  if (bytesPerSec >= kb) return '${(bytesPerSec / kb).toStringAsFixed(1)} KB/s';
  return '${bytesPerSec.round()} B/s';
}

/// Fetches non-root Android telemetry via `com.dockwaala/stats` and computes
/// live network up/down speeds from consecutive byte-counter samples.
class DeviceStatsService {
  static const MethodChannel _channel = MethodChannel('com.dockwaala/stats');

  final DateTime Function() _nowProvider;
  int? _lastRxBytes;
  int? _lastTxBytes;
  DateTime? _lastSampleTime;

  DeviceStatsService({DateTime Function()? nowProvider})
      : _nowProvider = nowProvider ?? DateTime.now;

  Future<DeviceStatsSnapshot?> fetchStats() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getDeviceStats',
      );
      if (raw == null) return null;

      final now = _nowProvider();
      final rx = (raw['rxBytes'] as num?)?.toInt() ?? 0;
      final tx = (raw['txBytes'] as num?)?.toInt() ?? 0;

      double rxSpeed = 0.0;
      double txSpeed = 0.0;
      if (_lastSampleTime != null && _lastRxBytes != null && _lastTxBytes != null) {
        final elapsedMs = now.difference(_lastSampleTime!).inMilliseconds;
        if (elapsedMs > 0) {
          final elapsedSec = elapsedMs / 1000.0;
          final dRx = (rx - _lastRxBytes!).clamp(0, 1 << 60);
          final dTx = (tx - _lastTxBytes!).clamp(0, 1 << 60);
          rxSpeed = dRx / elapsedSec;
          txSpeed = dTx / elapsedSec;
        }
      }

      _lastRxBytes = rx;
      _lastTxBytes = tx;
      _lastSampleTime = now;

      return DeviceStatsSnapshot(
        rxBytesPerSec: rxSpeed,
        txBytesPerSec: txSpeed,
        ramUsedBytes: (raw['ramUsedBytes'] as num?)?.toInt() ?? 0,
        ramTotalBytes: (raw['ramTotalBytes'] as num?)?.toInt() ?? 0,
        storageUsedBytes: (raw['storageUsedBytes'] as num?)?.toInt() ?? 0,
        storageTotalBytes: (raw['storageTotalBytes'] as num?)?.toInt() ?? 0,
        batteryLevel: (raw['batteryLevel'] as num?)?.toInt() ?? 0,
        batteryTempC: (raw['batteryTempC'] as num?)?.toDouble() ?? 0.0,
        batteryVoltageMv: (raw['batteryVoltageMv'] as num?)?.toInt() ?? 0,
        isCharging: (raw['isCharging'] as bool?) ?? false,
        deviceModel: (raw['deviceModel'] as String?) ?? 'Android Device',
        androidVersion: (raw['androidVersion'] as String?) ?? '--',
      );
    } catch (_) {
      return null;
    }
  }
}
