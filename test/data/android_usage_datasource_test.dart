import 'package:digitra/data/datasources/android_usage_datasource.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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

    expect(await AndroidUsageDataSource().checkUsagePermission(), isTrue);
  });

  test('openUsageSettings invokes native method', () async {
    var invoked = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'openUsageSettings');
      invoked = true;
      return null;
    });

    await AndroidUsageDataSource().openUsageSettings();
    expect(invoked, isTrue);
  });

  test('getUsageEvents parses native events', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'getUsageEvents');
      return [
        {
          'packageName': 'app.a',
          'type': 'foreground',
          'timestampMillis': 1000,
        },
      ];
    });

    final events = await AndroidUsageDataSource().getUsageEvents(
      start: DateTime.utc(1970),
      end: DateTime.utc(1970, 1, 1, 0, 0, 2),
    );

    expect(events.single.packageName, 'app.a');
    expect(events.single.type, RawUsageEventType.foreground);
    expect(events.single.timestamp.millisecondsSinceEpoch, 1000);
  });
}
