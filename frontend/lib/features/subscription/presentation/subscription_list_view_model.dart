import 'package:subslife/core/presentation/view_model.dart';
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

  bool get isLoadFailed => _repository.snapshot.isLoadFailed;

  String get searchQuery => _searchQuery;

  bool get isSearching => _searchQuery.isNotEmpty;

  SubscriptionStatus get selectedStatus => _selectedStatus;

  /// 選んだ状態のうち、名前か、表示中の言語のカテゴリ名が検索語を含むもの。
  List<Subscription> visibleSubscriptions({
    required String Function(SubscriptionCategory category) categoryNameOf,
  }) {
    final query = _searchQuery.toLowerCase();
    return _items
        .withStatus(_selectedStatus)
        .where(
          (item) =>
              item.name.toLowerCase().contains(query) ||
              categoryNameOf(item.category).toLowerCase().contains(query),
        )
        .toList();
  }

  DateTime nextBillingDateOf(Subscription subscription) =>
      subscription.nextBillingDate(from: _clock());

  int countOf(SubscriptionStatus status) => _items.withStatus(status).length;

  double get monthlyTotal => _items.active.totalMonthlyPrice;

  double get yearlyTotal => monthlyTotal * 12;

  Future<void> load() => _repository.load();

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
