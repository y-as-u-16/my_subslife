import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:subslife/app/app.dart';
import 'package:subslife/app/app_dependencies.dart';
import 'package:subslife/app/launch_splash.dart';
import 'package:subslife/core/ads/ad_service.dart';
import 'package:subslife/core/database/app_database.dart';
import 'package:subslife/features/expense/domain/expense_draft.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/settings/data/cloud_sync_service.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_draft.dart';

/// 架空のデータだけで動かす、撮影用の入り口。Firebase と広告は使わない。
Future<void> main() async {
  final launch = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ja_JP');
  await initializeDateFormatting('en_US');

  final dependencies = AppDependencies(
    database: AppDatabase(),
    cloud: _NoCloud(),
    // 0 時にしないと、既知の不具合（#16）で「あと◯日」が 1 日少なく出る。
    clock: () => DateTime(2026, 12, 18),
    ads: const _NoAds(),
  );
  await _seed(dependencies);
  runApp(
    SubsLifeApp(
      dependencies: dependencies,
      splashHold: LaunchSplash.holdAfter(launch.elapsed),
    ),
  );
}

Future<void> _seed(AppDependencies dependencies) async {
  final subscriptions = dependencies.subscriptions;
  await subscriptions.load();
  if (subscriptions.snapshot.items.isNotEmpty) return;

  await dependencies.budget.setMonthlyBudget(80000);
  for (final (name, price, cycle, category, status, next) in _subscriptions) {
    await subscriptions.add(
      SubscriptionDraft(
        name: name,
        price: price,
        billingCycle: cycle,
        startDate: DateTime(2025, 4, next.day),
        nextBillingDate: next,
        category: category,
        status: status,
      ),
    );
  }
  for (final (day, amount, category, description) in _expenses) {
    await dependencies.expenses.add(
      ExpenseDraft(
        amount: amount,
        category: category,
        description: description,
        date: day,
      ),
    );
  }
}

const _active = SubscriptionStatus.active;
const _monthly = BillingCycle.monthly;

// 年額や翌月の支払いを混ぜると、既知の不具合（#16）で画面どうしの合計がそろわない。
final _subscriptions = [
  (
    'シネマ見放題',
    1490.0,
    _monthly,
    SubscriptionCategory.entertainment,
    _active,
    DateTime(2026, 12, 20),
  ),
  (
    'ミュージック',
    1080.0,
    _monthly,
    SubscriptionCategory.entertainment,
    _active,
    DateTime(2026, 12, 22),
  ),
  (
    'クラウド保存 200GB',
    450.0,
    _monthly,
    SubscriptionCategory.work,
    _active,
    DateTime(2026, 12, 24),
  ),
  (
    'ジム会員',
    7980.0,
    _monthly,
    SubscriptionCategory.health,
    _active,
    DateTime(2026, 12, 27),
  ),
  (
    '英会話レッスン',
    3980.0,
    _monthly,
    SubscriptionCategory.education,
    _active,
    DateTime(2026, 12, 29),
  ),
  (
    'デザインツール',
    2400.0,
    _monthly,
    SubscriptionCategory.work,
    _active,
    DateTime(2026, 12, 28),
  ),
  (
    'ニュース電子版',
    980.0,
    _monthly,
    SubscriptionCategory.lifestyle,
    SubscriptionStatus.trial,
    DateTime(2026, 12, 31),
  ),
  (
    'ゲームパス',
    850.0,
    _monthly,
    SubscriptionCategory.entertainment,
    SubscriptionStatus.cancelled,
    DateTime(2026, 12, 10),
  ),
];

final _expenses = [
  (DateTime(2026, 12, 18, 8), 480.0, ExpenseCategory.food, 'カフェ'),
  (DateTime(2026, 12, 17, 12), 1200.0, ExpenseCategory.food, 'ランチ'),
  (DateTime(2026, 12, 16, 19), 4820.0, ExpenseCategory.food, 'スーパー'),
  (DateTime(2026, 12, 15, 9), 3000.0, ExpenseCategory.transport, '交通系 IC チャージ'),
  (DateTime(2026, 12, 13, 15), 6980.0, ExpenseCategory.shopping, '冬用の手袋とマフラー'),
  (DateTime(2026, 12, 10, 10), 8640.0, ExpenseCategory.utility, '電気代'),
  (DateTime(2026, 12, 6, 18), 1900.0, ExpenseCategory.entertainment, '映画'),
  (DateTime(2026, 12, 3, 11), 2200.0, ExpenseCategory.medical, '歯医者'),
  (DateTime(2026, 11, 20, 11), 32400.0, ExpenseCategory.food, '食費まとめ'),
  (DateTime(2026, 10, 20, 11), 41800.0, ExpenseCategory.shopping, '買い物まとめ'),
  (DateTime(2026, 9, 20, 11), 28600.0, ExpenseCategory.food, '食費まとめ'),
  (DateTime(2026, 8, 20, 11), 36200.0, ExpenseCategory.food, '食費まとめ'),
  (DateTime(2026, 7, 20, 11), 30100.0, ExpenseCategory.food, '食費まとめ'),
];

class _NoAds extends AdService {
  const _NoAds();

  @override
  String get bannerAdUnitId => '';
}

class _NoCloud implements CloudSyncService {
  @override
  bool get isSignedIn => false;

  @override
  Future<void> signIn() async => throw Exception('デモでは使えません');

  @override
  Future<void> upload({
    required List<Subscription> subscriptions,
    required List<ExpenseEntry> expenses,
  }) async {}
}
