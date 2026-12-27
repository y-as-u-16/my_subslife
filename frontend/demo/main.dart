import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:subslife/app/app.dart';
import 'package:subslife/app/app_dependencies.dart';
import 'package:subslife/app/launch_splash.dart';
import 'package:subslife/core/ads/ad_service.dart';
import 'package:subslife/core/database/app_database.dart';
import 'package:subslife/features/expense/domain/expense_draft.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/settings/domain/app_language.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_draft.dart';

/// 架空のデータだけで動かす、撮影用の入り口。広告は使わない。
Future<void> main() async {
  final launch = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ja_JP');
  await initializeDateFormatting('en_US');

  final dependencies = AppDependencies(
    database: AppDatabase(),
    clock: () => DateTime(2026, 12, 18),
    ads: const _NoAds(),
  );
  await dependencies.language.load();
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

  final isJapanese = _isJapanese(dependencies.language.language);
  await dependencies.budget.setMonthlyBudget(80000);
  for (final (name, price, cycle, category, status, next) in _subscriptions) {
    await subscriptions.add(
      SubscriptionDraft(
        name: isJapanese ? name.ja : name.en,
        price: price,
        billingCycle: cycle,
        startDate: DateTime(next.year - 1, next.month, next.day),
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
        description: isJapanese ? description.ja : description.en,
        date: day,
      ),
    );
  }
}

bool _isJapanese(AppLanguage language) => switch (language) {
  AppLanguage.japanese => true,
  AppLanguage.english => false,
  AppLanguage.system =>
    WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'ja',
};

const _active = SubscriptionStatus.active;
const _monthly = BillingCycle.monthly;

// 月額だけなので、ホームの月額換算とカレンダーの引き落とし額が同じになる。
final _subscriptions = [
  (
    (ja: 'シネマ見放題', en: 'Movie Streaming'),
    1490.0,
    _monthly,
    SubscriptionCategory.entertainment,
    _active,
    DateTime(2026, 12, 20),
  ),
  (
    (ja: 'ミュージック', en: 'Music'),
    1080.0,
    _monthly,
    SubscriptionCategory.entertainment,
    _active,
    DateTime(2026, 12, 22),
  ),
  (
    (ja: 'クラウド保存 200GB', en: 'Cloud Storage 200GB'),
    450.0,
    _monthly,
    SubscriptionCategory.work,
    _active,
    DateTime(2026, 12, 24),
  ),
  (
    (ja: 'ジム会員', en: 'Gym Membership'),
    7980.0,
    _monthly,
    SubscriptionCategory.health,
    _active,
    DateTime(2026, 12, 27),
  ),
  (
    (ja: '英会話レッスン', en: 'Language Lessons'),
    3980.0,
    _monthly,
    SubscriptionCategory.education,
    _active,
    DateTime(2026, 12, 29),
  ),
  (
    (ja: 'デザインツール', en: 'Design Tool'),
    2400.0,
    _monthly,
    SubscriptionCategory.work,
    _active,
    DateTime(2026, 12, 28),
  ),
  (
    (ja: 'ニュース電子版', en: 'Digital News'),
    980.0,
    _monthly,
    SubscriptionCategory.lifestyle,
    SubscriptionStatus.trial,
    DateTime(2026, 12, 31),
  ),
  (
    (ja: 'ゲームパス', en: 'Game Library'),
    850.0,
    _monthly,
    SubscriptionCategory.entertainment,
    SubscriptionStatus.cancelled,
    DateTime(2026, 12, 10),
  ),
];

final _expenses = [
  (
    DateTime(2026, 12, 18, 8),
    480.0,
    ExpenseCategory.food,
    (ja: 'カフェ', en: 'Coffee'),
  ),
  (
    DateTime(2026, 12, 17, 12),
    1200.0,
    ExpenseCategory.food,
    (ja: 'ランチ', en: 'Lunch'),
  ),
  (
    DateTime(2026, 12, 16, 19),
    4820.0,
    ExpenseCategory.food,
    (ja: 'スーパー', en: 'Groceries'),
  ),
  (
    DateTime(2026, 12, 15, 9),
    3000.0,
    ExpenseCategory.transport,
    (ja: '交通系 IC チャージ', en: 'Transit Card'),
  ),
  (
    DateTime(2026, 12, 13, 15),
    6980.0,
    ExpenseCategory.shopping,
    (ja: '冬用の手袋とマフラー', en: 'Gloves and Scarf'),
  ),
  (
    DateTime(2026, 12, 10, 10),
    8640.0,
    ExpenseCategory.utility,
    (ja: '電気代', en: 'Electricity'),
  ),
  (
    DateTime(2026, 12, 6, 18),
    1900.0,
    ExpenseCategory.entertainment,
    (ja: '映画', en: 'Movie'),
  ),
  (
    DateTime(2026, 12, 3, 11),
    2200.0,
    ExpenseCategory.medical,
    (ja: '歯医者', en: 'Dentist'),
  ),
  (
    DateTime(2026, 11, 20, 11),
    32400.0,
    ExpenseCategory.food,
    (ja: '食費まとめ', en: 'Food'),
  ),
  (
    DateTime(2026, 10, 20, 11),
    41800.0,
    ExpenseCategory.shopping,
    (ja: '買い物まとめ', en: 'Shopping'),
  ),
  (
    DateTime(2026, 9, 20, 11),
    28600.0,
    ExpenseCategory.food,
    (ja: '食費まとめ', en: 'Food'),
  ),
  (
    DateTime(2026, 8, 20, 11),
    36200.0,
    ExpenseCategory.food,
    (ja: '食費まとめ', en: 'Food'),
  ),
  (
    DateTime(2026, 7, 20, 11),
    30100.0,
    ExpenseCategory.food,
    (ja: '食費まとめ', en: 'Food'),
  ),
];

class _NoAds extends AdService {
  const _NoAds();

  @override
  Future<String> resolveBannerAdUnitId() async => '';
}
