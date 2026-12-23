import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_list_view_model.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/samples.dart';

void main() {
  late FakeSubscriptionRepository repository;
  late SubscriptionListViewModel viewModel;
  late DayChanges dayChanges;
  late DateTime now;

  List<String> visibleIds() =>
      viewModel.visibleSubscriptions.map((item) => item.id).toList();

  setUp(() {
    repository = FakeSubscriptionRepository();
    now = DateTime(2025, 6, 14, 10);
    dayChanges = DayChanges(() => now);
    viewModel = SubscriptionListViewModel(
      repository: repository,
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

  test('最初は契約中だけを出し、状態を選ぶと切り替わる', () {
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
    expect(viewModel.monthlyTotal, 1500);
    expect(viewModel.yearlyTotal, 18000);
  });

  test('失敗した操作に合わせて文言を変える', () {
    String? messageOf(RepositoryOperation operation) {
      repository.emit(failure: RepositoryFailure(operation, '原因'));
      return viewModel.errorMessage;
    }

    expect(messageOf(RepositoryOperation.load), 'サブスクリプションの読み込みに失敗しました: 原因');
    expect(messageOf(RepositoryOperation.add), 'サブスクリプションの追加に失敗しました: 原因');
    expect(messageOf(RepositoryOperation.update), 'サブスクリプションの更新に失敗しました: 原因');
    expect(messageOf(RepositoryOperation.delete), 'サブスクリプションの削除に失敗しました: 原因');
  });

  test('再試行すると、エラーを消してから読み直す', () async {
    repository.emit(
      failure: const RepositoryFailure(RepositoryOperation.load, '原因'),
    );

    await viewModel.retry();

    expect(viewModel.errorMessage, isNull);
    expect(repository.loadCount, 1);
  });

  test('読み込み中かどうかと読み込みは Repository に任せる', () async {
    await viewModel.load();
    expect(repository.loadCount, 1);

    repository.emit(isLoading: true);
    expect(viewModel.isLoading, isTrue);
  });
}
