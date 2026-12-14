import 'package:digitra/data/datasources/android_usage_datasource.dart';
import 'package:digitra/data/services/usage_event_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final base = DateTime.utc(2026, 1, 10, 10);

  RawUsageEvent event(String packageName, RawUsageEventType type, int minutes) {
    return RawUsageEvent(
      packageName: packageName,
      type: type,
      timestamp: base.add(Duration(minutes: minutes)),
    );
  }

  test('pairs foreground with background and app switches', () {
    final intervals = normalizeUsageEvents([
      event('app.a', RawUsageEventType.foreground, 0),
      event('app.b', RawUsageEventType.foreground, 5),
      event('app.b', RawUsageEventType.background, 10),
    ]);

    expect(intervals, hasLength(2));
    expect(intervals[0].packageName, 'app.a');
    expect(intervals[0].duration, const Duration(minutes: 5));
    expect(intervals[1].packageName, 'app.b');
    expect(intervals[1].duration, const Duration(minutes: 5));
  });

  test('screen off closes the active interval', () {
    final intervals = normalizeUsageEvents([
      event('app.a', RawUsageEventType.foreground, 0),
      event('app.a', RawUsageEventType.screenOff, 3),
    ]);

    expect(intervals, hasLength(1));
    expect(intervals.single.duration, const Duration(minutes: 3));
  });

  test('unpaired foreground events are dropped without a window end', () {
    final intervals = normalizeUsageEvents([
      event('app.a', RawUsageEventType.foreground, 0),
    ]);

    expect(intervals, isEmpty);
  });

  test('unpaired foreground events close at the window end', () {
    final intervals = normalizeUsageEvents([
      event('app.a', RawUsageEventType.foreground, 0),
    ], windowEnd: base.add(const Duration(minutes: 4)));

    expect(intervals.single.duration, const Duration(minutes: 4));
  });

  test('excluded packages never become records', () {
    final intervals = normalizeUsageEvents([
      event('com.example.digitra', RawUsageEventType.foreground, 0),
      event('com.example.digitra', RawUsageEventType.background, 2),
    ], excludedPackage: 'com.example.digitra');

    expect(intervals, isEmpty);
  });

  test('cross-midnight intervals keep their full duration', () {
    final start = DateTime.utc(2026, 1, 10, 23, 55);
    final end = DateTime.utc(2026, 1, 11, 0, 10);
    final intervals = normalizeUsageEvents([
      RawUsageEvent(
        packageName: 'app.a',
        type: RawUsageEventType.foreground,
        timestamp: start,
      ),
      RawUsageEvent(
        packageName: 'app.a',
        type: RawUsageEventType.background,
        timestamp: end,
      ),
    ]);

    expect(intervals.single.duration, const Duration(minutes: 15));
  });
}
