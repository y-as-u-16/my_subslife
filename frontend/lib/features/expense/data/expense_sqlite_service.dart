import 'package:subslife/core/database/app_database.dart';
import 'package:subslife/features/expense/data/expense_mapper.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';

class ExpenseSqliteService {
  const ExpenseSqliteService(this._database);

  static const _table = 'expense_entries';

  final AppDatabase _database;

  Future<List<ExpenseEntry>> fetchAll() async {
    final db = await _database.connection;
    final rows = await db.query(_table, orderBy: 'date DESC');
    return rows.map(expenseFromMap).toList();
  }

  Future<void> insert(ExpenseEntry expense) async {
    final db = await _database.connection;
    await db.insert(_table, expenseToMap(expense));
  }

  Future<void> update(ExpenseEntry expense) async {
    final db = await _database.connection;
    await db.update(
      _table,
      expenseToMap(expense),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _database.connection;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
