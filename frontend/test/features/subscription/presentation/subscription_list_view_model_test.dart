import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_labels.dart';
import 'package:subslife/features/subscription/presentation/subscription_list_view_model.dart';

import '../../../support/fake_rates.dart';
import '../../../support/fake_repositories.dart';
import '../../../support/localized_app.dart';
import '../../../support/samples.dart';

void main() {
  late FakeSubscriptionRepository repository;
  late FakeCurrencyRepository currency;
  late SubscriptionListViewModel viewModel;
  late DayChanges dayChanges;
  late DateTime now;

  List<String> visibleIds([Locale locale = japanese]) => viewModel
      .visibleSubscriptions(
        categoryNameOf: (category) =>
            category.label(lookupAppLocalizations(locale)),
      )
      .map((item) => item.id)
      .toList();

  setUp(() {
    repository = FakeSubscriptionRepository();
    currency = FakeCurrencyRepository();
    now = DateTime(2025, 6, 14, 10);
    dayChanges = DayChanges(() => now);
    viewModel = SubscriptionListViewModel(
      repository: repository,
      currency: currency,
      clock: () => now,
      dayChanges: dayChanges,
    );
    repository.emit(
      items: [
        subscription(price: 1000),
        subscription(
          id: 'work',
          name: 'GitHub',
          price: 500,
          category: SubscriptionCategory.work,
        ),
        subscription(id: 'old', status: SubscriptionStatus.cancelled),
        subscription(id: 'trial', status: SubscriptionStatus.trial),
      ],
    );
  });

  test('最初は契約中だけを登録した順に出し、状態を選ぶと切り替わる', () {
    expect(viewModel.selectedStatus, SubscriptionStatus.active);
    expect(visibleIds(), ['sub-1', 'work']);

    viewModel.selectStatus(SubscriptionStatus.cancelled);
    expect(visibleIds(), ['old']);

    viewModel.selectStatus(SubscriptionStatus.trial);
    expect(visibleIds(), ['trial']);
  });

  test('名前とカテゴリ名を、大文字小文字を区別せずに検索する', () {
    viewModel.search('GITHUB');
    expect(visibleIds(), ['work']);
    expect(viewModel.isSearching, isTrue);
    expect(viewModel.searchQuery, 'GITHUB');

    viewModel.search('エンタメ');
    expect(visibleIds(), ['sub-1']);
    expect(visibleIds(english), isEmpty);

    viewModel.search('entertainment');
    expect(visibleIds(english), ['sub-1']);

    viewModel.search('');
    expect(visibleIds(), ['sub-1', 'work']);
    expect(viewModel.isSearching, isFalse);
  });

  test('次回請求日は、請求日を過ぎると次の回へ進む', () {
    final item = subscription();
    var notifications = 0;
    viewModel.addListener(() => notifications++);
    expect(viewModel.nextBillingDateOf(item), DateTime(2025, 6, 15));

    now = DateTime(2025, 6, 16);
    dayChanges.check();

    expect(notifications, 1);
    expect(viewModel.nextBillingDateOf(item), DateTime(2025, 7, 15));
  });

  test('集計は検索や絞り込みの影響を受けない', () {
    viewModel
      ..search('該当なし')
      ..selectStatus(SubscriptionStatus.trial);

    expect(viewModel.countOf(SubscriptionStatus.active), 2);
    expect(viewModel.countOf(SubscriptionStatus.cancelled), 1);
    expect(viewModel.countOf(SubscriptionStatus.trial), 1);
    expect(viewModel.monthlyTotal.money, yen(1500));
    expect(viewModel.yearlyTotal, yen(18000));
  });

  test('レートが届くと、画面へ伝える', () {
    var notifications = 0;
    viewModel.addListener(() => notifications++);

    currency.receive(yenRate(160));

    expect(notifications, 1);
  });

  test('読み込みの失敗を知らせる', () {
    expect(viewModel.isLoadFailed, isFalse);

    repository.emit(isLoadFailed: true);

    expect(viewModel.isLoadFailed, isTrue);
  });

  test('読み込み中かどうかと読み込みは Repository に任せる', () async {
    await viewModel.load();
    expect(repository.loadCount, 1);

    repository.emit(isLoading: true);
    expect(viewModel.isLoading, isTrue);
  });
}
