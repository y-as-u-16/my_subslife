import 'package:subslife/core/ads/ad_service.dart';
import 'package:subslife/core/database/app_database.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/budget/data/budget_repository_impl.dart';
import 'package:subslife/features/budget/domain/budget_repository.dart';
import 'package:subslife/features/expense/data/expense_repository_impl.dart';
import 'package:subslife/features/expense/data/expense_sqlite_service.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';
import 'package:subslife/features/settings/data/cloud_sync_repository_impl.dart';
import 'package:subslife/features/settings/data/cloud_sync_service.dart';
import 'package:subslife/features/settings/domain/cloud_sync_repository.dart';
import 'package:subslife/features/subscription/data/subscription_repository_impl.dart';
import 'package:subslife/features/subscription/data/subscription_sqlite_service.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';
import 'package:uuid/uuid.dart';

/// アプリ全体で 1 つずつ持つものを組み立てる。
///
/// 抽象クラスと実装を結び付けるのはここだけで、画面は実装を知らない。
class AppDependencies {
  AppDependencies({
    required AppDatabase database,
    required CloudSyncService cloud,
    this.clock = DateTime.now,
    this.ads = const AdService(),
  }) : dayChanges = DayChanges(clock) {
    final subscriptionService = SubscriptionSqliteService(database);
    final expenseService = ExpenseSqliteService(database);
    subscriptions = SubscriptionRepositoryImpl(
      service: subscriptionService,
      clock: clock,
      generateId: const Uuid().v4,
    );
    expenses = ExpenseRepositoryImpl(
      service: expenseService,
      clock: clock,
      generateId: const Uuid().v4,
    );
    cloudSync = CloudSyncRepositoryImpl(
      cloud: cloud,
      subscriptions: subscriptionService,
      expenses: expenseService,
    );
  }

  final Clock clock;
  final DayChanges dayChanges;
  final AdService ads;
  final BudgetRepository budget = BudgetRepositoryImpl();
  late final SubscriptionRepository subscriptions;
  late final ExpenseRepository expenses;
  late final CloudSyncRepository cloudSync;
}
