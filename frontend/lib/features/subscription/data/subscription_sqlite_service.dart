import 'package:subslife/core/database/app_database.dart';
import 'package:subslife/features/subscription/data/subscription_mapper.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

class SubscriptionSqliteService {
  const SubscriptionSqliteService(this._database);

  static const _table = 'subscriptions';

  final AppDatabase _database;

  Future<List<Subscription>> fetchAll() async {
    final db = await _database.connection;
    final rows = await db.query(_table);
    return rows.map(subscriptionFromMap).toList();
  }

  Future<void> insert(Subscription subscription) async {
    final db = await _database.connection;
    await db.insert(_table, subscriptionToMap(subscription));
  }

  Future<void> update(Subscription subscription) async {
    final db = await _database.connection;
    await db.update(
      _table,
      subscriptionToMap(subscription),
      where: 'id = ?',
      whereArgs: [subscription.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _database.connection;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
