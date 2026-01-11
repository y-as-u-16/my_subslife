import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/subscription.dart';
import '../models/expense_entry.dart';

/// ローカルデータベースサービス
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  /// データベースインスタンスを取得
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  /// データベースを初期化
  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'subslife.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  /// データベーステーブルを作成
  Future<void> _onCreate(Database db, int version) async {
    // サブスクリプションテーブル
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

    // 家計簿エントリーテーブル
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

  // ================== サブスクリプション関連 ==================

  /// サブスクリプションを挿入
  Future<int> insertSubscription(Subscription subscription) async {
    final db = await database;
    return await db.insert('subscriptions', subscription.toMap());
  }

  /// すべてのサブスクリプションを取得
  Future<List<Subscription>> getAllSubscriptions() async {
    final db = await database;
    final maps = await db.query('subscriptions');
    return maps.map((map) => Subscription.fromJson(map)).toList();
  }

  /// アクティブなサブスクリプションを取得
  Future<List<Subscription>> getActiveSubscriptions() async {
    final db = await database;
    final maps = await db.query(
      'subscriptions',
      where: 'status = ?',
      whereArgs: ['active'],
    );
    return maps.map((map) => Subscription.fromJson(map)).toList();
  }

  /// サブスクリプションをIDで取得
  Future<Subscription?> getSubscriptionById(String id) async {
    final db = await database;
    final maps = await db.query(
      'subscriptions',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Subscription.fromJson(maps.first);
    }
    return null;
  }

  /// サブスクリプションを更新
  Future<int> updateSubscription(Subscription subscription) async {
    final db = await database;
    return await db.update(
      'subscriptions',
      subscription.toMap(),
      where: 'id = ?',
      whereArgs: [subscription.id],
    );
  }

  /// サブスクリプションを削除
  Future<int> deleteSubscription(String id) async {
    final db = await database;
    return await db.delete(
      'subscriptions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 特定の日付範囲のサブスクリプション請求を取得
  Future<List<Subscription>> getSubscriptionsInDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await database;
    final maps = await db.query(
      'subscriptions',
      where: 'nextBillingDate >= ? AND nextBillingDate <= ? AND status = ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
        'active',
      ],
    );
    return maps.map((map) => Subscription.fromJson(map)).toList();
  }

  // ================== 家計簿エントリー関連 ==================

  /// 家計簿エントリーを挿入
  Future<int> insertExpenseEntry(ExpenseEntry entry) async {
    final db = await database;
    final map = entry.toMap();
    
    return await db.insert('expense_entries', map);
  }

  /// すべての家計簿エントリーを取得
  Future<List<ExpenseEntry>> getAllExpenseEntries() async {
    final db = await database;
    final maps = await db.query('expense_entries', orderBy: 'date DESC');
    return maps.map((map) => ExpenseEntry.fromJson(map)).toList();
  }

  /// 特定の日付範囲の家計簿エントリーを取得
  Future<List<ExpenseEntry>> getExpenseEntriesInDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await database;
    final maps = await db.query(
      'expense_entries',
      where: 'date >= ? AND date <= ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
      orderBy: 'date DESC',
    );
    return maps.map((map) => ExpenseEntry.fromJson(map)).toList();
  }

  /// 家計簿エントリーをIDで取得
  Future<ExpenseEntry?> getExpenseEntryById(String id) async {
    final db = await database;
    final maps = await db.query(
      'expense_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return ExpenseEntry.fromJson(maps.first);
    }
    return null;
  }

  /// 家計簿エントリーを更新
  Future<int> updateExpenseEntry(ExpenseEntry entry) async {
    final db = await database;
    return await db.update(
      'expense_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  /// 家計簿エントリーを削除
  Future<int> deleteExpenseEntry(String id) async {
    final db = await database;
    return await db.delete(
      'expense_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 月別の支出合計を取得
  Future<Map<String, double>> getMonthlyExpenseTotal(int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0);
    
    final maps = await db.rawQuery('''
      SELECT category, SUM(amount) as total
      FROM expense_entries
      WHERE date >= ? AND date <= ?
      GROUP BY category
    ''', [
      startDate.toIso8601String(),
      endDate.toIso8601String(),
    ]);

    final result = <String, double>{};
    for (final map in maps) {
      result[map['category'] as String] = (map['total'] as num).toDouble();
    }
    return result;
  }

  // ================== ユーティリティ ==================

  /// データベースをクローズ
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }

  /// データベースを削除（開発・テスト用）
  Future<void> deleteDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'subslife.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
