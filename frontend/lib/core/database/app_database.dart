import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// 端末内の SQLite への接続。
///
/// ファイル名・テーブル・列は、既存の利用者のデータを読むために変えられない。
class AppDatabase {
  static const _fileName = 'subslife.db';
  static const _version = 1;

  Future<Database>? _connection;

  Future<Database> get connection {
    final current = _connection;
    if (current != null) return current;

    final opening = _open();
    _connection = opening;
    // 失敗した接続を覚えたままにすると、再試行しても同じ失敗が返り続ける。
    opening.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_connection, opening)) _connection = null;
      },
    );
    return opening;
  }

  Future<void> close() async {
    final current = _connection;
    _connection = null;
    await (await current)?.close();
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _fileName);
    return openDatabase(path, version: _version, onCreate: _createTables);
  }

  Future<void> _createTables(Database db, int version) async {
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
  }
}
