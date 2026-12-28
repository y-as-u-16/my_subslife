import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// 組み替え前の版（v1.0.7）が作るデータベースを、アプリのコードを使わずに再現する。
///
/// 既存の利用者のデータを読めることを確かめるため、スキーマは意図的に
/// ここへ書き写している。アプリ側のスキーマが変わっても、ここは変えない。
class LegacyDatabase {
  LegacyDatabase._(this._directory);

  static const fileName = 'subslife.db';

  final Directory _directory;

  String get path => join(_directory.path, fileName);

  static Future<LegacyDatabase> prepare() async {
    sqfliteFfiInit();
    databaseFactoryOrNull = databaseFactoryFfiNoIsolate;
    final directory = Directory.systemTemp.createTempSync('subslife_test');
    await databaseFactoryFfiNoIsolate.setDatabasesPath(directory.path);
    return LegacyDatabase._(directory);
  }

  Future<void> create({
    List<Map<String, Object?>> subscriptions = const [],
    List<Map<String, Object?>> expenses = const [],
  }) async {
    final db = await _open(
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE subscriptions (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            price REAL NOT NULL,
            currency TEXT NOT NULL DEFAULT 'JPY',
            billingCycle TEXT NOT NULL,
            customCycleDays INTEGER,
            startDate TEXT NOT NULL,
            nextBillingDate TEXT NOT NULL,
            category TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'active',
            memo TEXT,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE expense_entries (
            id TEXT PRIMARY KEY,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL,
            date TEXT NOT NULL,
            isSubscription INTEGER NOT NULL DEFAULT 0,
            subscriptionId TEXT,
            aiSuggested INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL,
            FOREIGN KEY (subscriptionId) REFERENCES subscriptions (id)
          )
        ''');
      },
    );
    for (final row in subscriptions) {
      await db.insert('subscriptions', row);
    }
    for (final row in expenses) {
      await db.insert('expense_entries', row);
    }
    await db.close();
  }

  /// アプリとは別の接続でテーブルの中身を読む。
  Future<List<Map<String, Object?>>> rows(String table) async {
    final db = await _open();
    final rows = await db.query(table);
    await db.close();
    return rows;
  }

  Future<void> execute(String sql) async {
    final db = await _open();
    await db.execute(sql);
    await db.close();
  }

  void dispose() {
    if (_directory.existsSync()) _directory.deleteSync(recursive: true);
  }

  Future<Database> _open({int? version, OnDatabaseCreateFn? onCreate}) {
    return databaseFactoryFfiNoIsolate.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: onCreate,
        singleInstance: false,
      ),
    );
  }
}

Map<String, Object?> subscriptionRow({
  String id = 'sub-1',
  String name = 'Netflix',
  double price = 1490,
  String currency = 'JPY',
  String billingCycle = 'monthly',
  int? customCycleDays,
  String? startDate,
  String? nextBillingDate,
  String category = 'entertainment',
  String status = 'active',
  String? memo,
}) {
  return {
    'id': id,
    'name': name,
    'price': price,
    'currency': currency,
    'billingCycle': billingCycle,
    'customCycleDays': customCycleDays,
    'startDate': startDate ?? '2025-01-15T10:20:30.123456',
    'nextBillingDate': nextBillingDate ?? '2025-02-15T00:00:00.000',
    'category': category,
    'status': status,
    'memo': memo,
    'createdAt': '2025-01-15T10:20:30.123456',
    'updatedAt': '2025-01-15T10:20:30.123456',
  };
}

Map<String, Object?> expenseRow({
  String id = 'exp-1',
  double amount = 1200,
  String category = 'food',
  String description = 'ランチ',
  String? date,
  int isSubscription = 0,
  String? subscriptionId,
  int aiSuggested = 0,
}) {
  return {
    'id': id,
    'amount': amount,
    'category': category,
    'description': description,
    'date': date ?? '2025-01-20T12:00:00.000',
    'isSubscription': isSubscription,
    'subscriptionId': subscriptionId,
    'aiSuggested': aiSuggested,
    'createdAt': '2025-01-20T12:00:00.000',
  };
}
