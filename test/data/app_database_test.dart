import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:digitra/data/database/app_database.dart';

void main() {
  test('drift spike: insert and read an application', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await db
        .into(db.applications)
        .insert(
          ApplicationsCompanion.insert(
            packageName: 'com.example.app',
            appName: 'Example',
            createdAt: DateTime.utc(2026, 12, 11),
            updatedAt: DateTime.utc(2026, 12, 11),
          ),
        );

    final rows = await db.select(db.applications).get();
    expect(rows, hasLength(1));
    expect(rows.single.packageName, 'com.example.app');
  });
}
