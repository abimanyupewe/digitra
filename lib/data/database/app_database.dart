import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Applications extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get packageName => text().unique()();
  TextColumn get appName => text()();
  BoolColumn get isSystemApp => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

class UsageRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get applicationId => integer().references(
        Applications,
        #id,
        onDelete: KeyAction.cascade,
      )();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime()();
  IntColumn get durationSeconds => integer()();
  DateTimeColumn get recordedAt => dateTime()();
}

class UsageSummaries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get periodType => text()();
  DateTimeColumn get periodStart => dateTime()();
  DateTimeColumn get periodEnd => dateTime()();
  IntColumn get totalDurationSeconds =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get generatedAt => dateTime()();
}

class UsageSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get applicationId => integer().references(
        Applications,
        #id,
        onDelete: KeyAction.cascade,
      )();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime()();
  IntColumn get durationSeconds => integer()();
  DateTimeColumn get createdAt => dateTime()();
}

class AppSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get settingKey => text().unique()();
  TextColumn get settingValue => text()();
  DateTimeColumn get updatedAt => dateTime()();
}

const _indexStatements = [
  'CREATE UNIQUE INDEX IF NOT EXISTS usage_records_interval '
      'ON usage_records (application_id, start_time, end_time)',
  'CREATE INDEX IF NOT EXISTS usage_records_start_time '
      'ON usage_records (start_time)',
  'CREATE INDEX IF NOT EXISTS usage_summaries_period '
      'ON usage_summaries (period_type, period_start)',
  'CREATE INDEX IF NOT EXISTS usage_sessions_application_id '
      'ON usage_sessions (application_id)',
  'CREATE INDEX IF NOT EXISTS usage_sessions_start_time '
      'ON usage_sessions (start_time)',
];

@DriftDatabase(
  tables: [
    Applications,
    UsageRecords,
    UsageSummaries,
    UsageSessions,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  // v1 was the Phase 0 spike (applications only); v2 adds the remaining tables.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(usageRecords);
            await m.createTable(usageSummaries);
            await m.createTable(usageSessions);
            await m.createTable(appSettings);
            await _createIndexes();
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _createIndexes() async {
    for (final statement in _indexStatements) {
      await customStatement(statement);
    }
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'digitra');
  }
}
