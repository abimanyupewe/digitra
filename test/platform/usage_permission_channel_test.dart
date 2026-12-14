import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:digitra/platform/usage_permission_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.example.digitra/usage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('checkUsagePermission returns native result', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'checkUsagePermission');
      return true;
    });

    expect(await UsagePermissionChannel().checkUsagePermission(), isTrue);
  });

  test('openUsageSettings invokes native method', () async {
    var invoked = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'openUsageSettings');
      invoked = true;
      return null;
    });

    await UsagePermissionChannel().openUsageSettings();
    expect(invoked, isTrue);
  });
}
