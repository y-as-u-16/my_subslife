import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/subscription/domain/billing_schedule.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';
import 'package:subslife/features/subscription/domain/subscription_summary.dart';

class SubscriptionListViewModel extends ViewModel {
  SubscriptionListViewModel({
    required SubscriptionRepository repository,
    required Clock clock,
    required DayChanges dayChanges,
  }) : _repository = repository,
       _clock = clock {
    listenTo(repository.changes);
    listenTo(dayChanges.stream);
  }

  final SubscriptionRepository _repository;
  final Clock _clock;

  String _searchQuery = '';
  SubscriptionStatus _selectedStatus = SubscriptionStatus.active;

  bool get isLoading => _repository.snapshot.isLoading;

  String? get errorMessage {
    final failure = _repository.snapshot.failure;
    if (failure == null) return null;
    final operation = switch (failure.operation) {
      RepositoryOperation.load => '読み込み',
      RepositoryOperation.add => '追加',
      RepositoryOperation.update => '更新',
      RepositoryOperation.delete => '削除',
    };
    return 'サブスクリプションの$operationに失敗しました: ${failure.cause}';
  }

  String get searchQuery => _searchQuery;

  bool get isSearching => _searchQuery.isNotEmpty;

  SubscriptionStatus get selectedStatus => _selectedStatus;

  /// 選んだ状態のうち、名前かカテゴリ名が検索語を含むもの。
  List<Subscription> get visibleSubscriptions {
    final query = _searchQuery.toLowerCase();
    return _items
        .withStatus(_selectedStatus)
        .where(
          (item) =>
              item.name.toLowerCase().contains(query) ||
              item.category.displayName.toLowerCase().contains(query),
        )
        .toList();
  }

  DateTime nextBillingDateOf(Subscription subscription) =>
      subscription.nextBillingDate(from: _clock());

  int countOf(SubscriptionStatus status) => _items.withStatus(status).length;

  double get monthlyTotal => _items.active.totalMonthlyPrice;

  double get yearlyTotal => monthlyTotal * 12;

  Future<void> load() => _repository.load();

  Future<void> retry() {
    _repository.clearFailure();
    return _repository.load();
  }

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectStatus(SubscriptionStatus status) {
    _selectedStatus = status;
    notifyListeners();
  }

  List<Subscription> get _items => _repository.snapshot.items;
}
