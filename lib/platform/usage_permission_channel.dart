import 'package:flutter/services.dart';

/// Spike for Phase 0: verifies the Kotlin MethodChannel contract.
class UsagePermissionChannel {
  UsagePermissionChannel({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('com.example.digitra/usage');

  final MethodChannel _channel;

  Future<bool> checkUsagePermission() async {
    final result = await _channel.invokeMethod<bool>('checkUsagePermission');
    return result ?? false;
  }

  Future<void> openUsageSettings() {
    return _channel.invokeMethod<void>('openUsageSettings');
  }
}
