import 'package:flutter/services.dart';

enum RawUsageEventType { foreground, background, screenOff, screenOn, shutdown }

class RawUsageEvent {
  const RawUsageEvent({
    required this.packageName,
    required this.type,
    required this.timestamp,
  });

  final String packageName;
  final RawUsageEventType type;
  final DateTime timestamp;
}

class InstalledApp {
  const InstalledApp({
    required this.packageName,
    required this.appName,
    required this.isSystemApp,
  });

  final String packageName;
  final String appName;
  final bool isSystemApp;
}

class UsageStat {
  const UsageStat({
    required this.packageName,
    required this.totalTimeInForeground,
    required this.lastTimeUsed,
  });

  final String packageName;
  final Duration totalTimeInForeground;
  final DateTime lastTimeUsed;
}

class AndroidUsageDataSource {
  AndroidUsageDataSource({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('com.example.digitra/usage');

  final MethodChannel _channel;

  Future<bool> checkUsagePermission() async {
    final result = await _channel.invokeMethod<bool>('checkUsagePermission');
    return result ?? false;
  }

  Future<void> openUsageSettings() {
    return _channel.invokeMethod<void>('openUsageSettings');
  }

  Future<List<InstalledApp>> getInstalledApps() async {
    final rows = await _channel.invokeListMethod<Object?>('getInstalledApps');
    if (rows == null) return const [];

    return rows
        .whereType<Map>()
        .map((row) {
          return InstalledApp(
            packageName: row['packageName'] as String? ?? '',
            appName: row['appName'] as String? ?? '',
            isSystemApp: row['isSystemApp'] as bool? ?? false,
          );
        })
        .where((app) => app.packageName.isNotEmpty)
        .toList();
  }

  Future<List<RawUsageEvent>> getUsageEvents({
    required DateTime start,
    required DateTime end,
  }) async {
    final rows = await _channel.invokeListMethod<Object?>('getUsageEvents', {
      'startMillis': start.millisecondsSinceEpoch,
      'endMillis': end.millisecondsSinceEpoch,
    });
    if (rows == null) return const [];

    final result = <RawUsageEvent>[];
    for (final row in rows.whereType<Map>()) {
      final type = _parseEventType(row['type'] as String?);
      final timestampMillis = row['timestampMillis'] as int?;
      final packageName = row['packageName'] as String?;
      if (type == null || timestampMillis == null || packageName == null) {
        continue;
      }
      result.add(
        RawUsageEvent(
          packageName: packageName,
          type: type,
          timestamp: DateTime.fromMillisecondsSinceEpoch(
            timestampMillis,
            isUtc: true,
          ),
        ),
      );
    }
    return result;
  }

  Future<List<UsageStat>> getUsageStats({
    required DateTime start,
    required DateTime end,
  }) async {
    final rows = await _channel.invokeListMethod<Object?>('getUsageStats', {
      'startMillis': start.millisecondsSinceEpoch,
      'endMillis': end.millisecondsSinceEpoch,
    });
    if (rows == null) return const [];

    return rows
        .whereType<Map>()
        .map((row) {
          return UsageStat(
            packageName: row['packageName'] as String? ?? '',
            totalTimeInForeground: Duration(
              milliseconds: row['totalTimeInForegroundMillis'] as int? ?? 0,
            ),
            lastTimeUsed: DateTime.fromMillisecondsSinceEpoch(
              row['lastTimeUsedMillis'] as int? ?? 0,
              isUtc: true,
            ),
          );
        })
        .where((stat) => stat.packageName.isNotEmpty)
        .toList();
  }

  RawUsageEventType? _parseEventType(String? value) {
    return switch (value) {
      'foreground' => RawUsageEventType.foreground,
      'background' => RawUsageEventType.background,
      'screenOff' => RawUsageEventType.screenOff,
      'screenOn' => RawUsageEventType.screenOn,
      'shutdown' => RawUsageEventType.shutdown,
      _ => null,
    };
  }
}
