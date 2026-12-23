import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/features/subscription/domain/billing_schedule.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_draft.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';

class SubscriptionFormViewModel extends ViewModel {
  SubscriptionFormViewModel({
    required SubscriptionRepository repository,
    required Clock clock,
    this.original,
  }) : _repository = repository,
       _clock = clock,
       _category = original?.category ?? SubscriptionCategory.entertainment,
       _billingCycle = original?.billingCycle ?? BillingCycle.monthly,
       _status = original?.status ?? SubscriptionStatus.active,
       _startDate = original?.startDate ?? clock();

  static const _maxNameLength = 50;
  static const _maxPrice = 1000000;
  static const _maxCustomCycleDays = 365;

  final SubscriptionRepository _repository;
  final Clock _clock;

  /// 編集するサブスク。新規追加なら null。
  final Subscription? original;

  SubscriptionCategory _category;
  BillingCycle _billingCycle;
  SubscriptionStatus _status;
  DateTime _startDate;
  bool _isSaving = false;

  bool get isEditing => original != null;

  SubscriptionCategory get category => _category;

  BillingCycle get billingCycle => _billingCycle;

  SubscriptionStatus get status => _status;

  DateTime get startDate => _startDate;

  DateTime get lastSelectableDate => _clock().add(const Duration(days: 365));

  bool get isSaving => _isSaving;

  void selectCategory(SubscriptionCategory category) {
    _category = category;
    notifyListeners();
  }

  void selectBillingCycle(BillingCycle cycle) {
    _billingCycle = cycle;
    notifyListeners();
  }

  void selectStatus(SubscriptionStatus status) {
    _status = status;
    notifyListeners();
  }

  void selectStartDate(DateTime date) {
    _startDate = date;
    notifyListeners();
  }

  String? validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'サービス名を入力してください';
    if (name.length > _maxNameLength) return 'サービス名は50文字以内で入力してください';
    return null;
  }

  String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) return '料金を入力してください';
    final price = double.tryParse(value);
    if (price == null || price <= 0) return '正しい料金を入力してください';
    if (price > _maxPrice) return '料金は100万円以下で入力してください';
    return null;
  }

  String? validateCustomCycleDays(String? value) {
    if (_billingCycle != BillingCycle.custom) return null;
    if (value == null || value.trim().isEmpty) return '周期の日数を入力してください';
    final days = int.tryParse(value);
    if (days == null || days < 1) return '1日以上の日数を入力してください';
    if (days > _maxCustomCycleDays) return '365日以下で入力してください';
    return null;
  }

  /// 検証を通った入力を保存する。保存できなければ例外を投げる。
  Future<void> save({
    required String name,
    required String price,
    required String customCycleDays,
    required String memo,
  }) async {
    _setSaving(true);
    try {
      final draft = _createDraft(
        name: name.trim(),
        price: double.parse(price),
        customCycleDays: int.tryParse(customCycleDays),
        memo: memo.trim(),
      );
      final original = this.original;
      if (original == null) {
        await _repository.add(draft);
      } else {
        await _repository.update(original, draft);
      }
    } finally {
      _setSaving(false);
    }
  }

  Future<void> delete() async {
    final original = this.original;
    if (original == null) return;
    await _repository.delete(original.id);
  }

  SubscriptionDraft _createDraft({
    required String name,
    required double price,
    required int? customCycleDays,
    required String memo,
  }) {
    final days = _billingCycle == BillingCycle.custom ? customCycleDays : null;
    return SubscriptionDraft(
      name: name,
      price: price,
      billingCycle: _billingCycle,
      customCycleDays: days,
      startDate: _startDate,
      nextBillingDate: calculateNextBillingDate(
        startDate: _startDate,
        cycle: _billingCycle,
        customCycleDays: days,
        now: _clock(),
      ),
      category: _category,
      status: _status,
      memo: memo.isEmpty ? null : memo,
    );
  }

  void _setSaving(bool isSaving) {
    _isSaving = isSaving;
    notifyListeners();
  }
}
