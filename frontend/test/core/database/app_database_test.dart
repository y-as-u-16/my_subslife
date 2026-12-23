import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/database/app_database.dart';

import '../../support/legacy_database.dart';

void main() {
  late LegacyDatabase legacy;
  late AppDatabase database;

  setUp(() async {
    legacy = await LegacyDatabase.prepare();
    database = AppDatabase();
  });

  tearDown(() async {
    await database.close();
    legacy.dispose();
  });

  Future<List<Map<String, Object?>>> schema(String table) async {
    final db = await database.connection;
    return db.rawQuery('PRAGMA table_info($table)');
  }

  test('新しく作る DB は、組み替え前の版と同じ列を持つ', () async {
    final created = {
      for (final table in ['subscriptions', 'expense_entries'])
        table: await schema(table),
    };
    await database.close();
    File(legacy.path).deleteSync();
    await legacy.create();

    for (final MapEntry(key: table, value: columns) in created.entries) {
      expect(columns, isNotEmpty);
      expect(await schema(table), columns);
    }
  });

  test('同時に求めても、接続は 1 つだけ開く', () async {
    final connections = await Future.wait([
      database.connection,
      database.connection,
    ]);
    expect(connections.first, same(connections.last));
  });

  test('開くのに失敗しても、次は開き直せる', () async {
    final obstacle = Directory(legacy.path)..createSync();
    await expectLater(database.connection, throwsA(anything));

    obstacle.deleteSync();
    expect((await database.connection).isOpen, isTrue);
  });
}
