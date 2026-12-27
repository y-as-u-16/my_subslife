import 'package:intl/date_symbol_data_local.dart';
import 'package:subslife/core/ads/ad_service.dart';
import 'package:subslife/core/ads/ads_consent.dart';
import 'package:subslife/core/ads/ads_gate.dart';
import 'package:subslife/core/ads/tracking_permission.dart';
import 'package:subslife/core/database/app_database.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/budget/data/budget_repository_impl.dart';
import 'package:subslife/features/budget/domain/budget_repository.dart';
import 'package:subslife/features/expense/data/expense_repository_impl.dart';
import 'package:subslife/features/expense/data/expense_sqlite_service.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';
import 'package:subslife/features/settings/data/language_repository_impl.dart';
import 'package:subslife/features/settings/domain/language_repository.dart';
import 'package:subslife/features/subscription/data/subscription_repository_impl.dart';
import 'package:subslife/features/subscription/data/subscription_sqlite_service.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';
import 'package:uuid/uuid.dart';

/// アプリ全体で 1 つずつ持つものを組み立てる。
///
/// 抽象クラスと実装を結び付けるのはここだけで、画面は実装を知らない。
class AppDependencies {
  AppDependencies._({
    required AppDatabase database,
    required this.clock,
    required this.adsGate,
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
  }

  /// 組み立てて、最初の描画までに要るものを読み込む。
  ///
  /// 言語を描画のあとに読むと、別の言語の画面が一瞬見えてしまう。
  static Future<AppDependencies> prepare({
    required AppDatabase database,
    Clock clock = DateTime.now,
    AdService ads = const AdService(),
    AdsConsent consent = const AdsConsent(),
    TrackingPermission tracking = const TrackingPermission(),
  }) async {
    await initializeDateFormatting();
    final dependencies = AppDependencies._(
      database: database,
      clock: clock,
      adsGate: AdsGate(ads: ads, consent: consent, tracking: tracking),
    );
    await dependencies.language.load();
    return dependencies;
  }

  final Clock clock;
  final DayChanges dayChanges;
  final AdsGate adsGate;
  final BudgetRepository budget = BudgetRepositoryImpl();
  final LanguageRepository language = LanguageRepositoryImpl();
  late final SubscriptionRepository subscriptions;
  late final ExpenseRepository expenses;
}
