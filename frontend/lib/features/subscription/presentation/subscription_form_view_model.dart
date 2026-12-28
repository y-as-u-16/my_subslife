import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/features/currency/domain/currency_repository.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/domain/subscription_draft.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';

/// 入力が保存できない理由。文にするのは画面の側。
enum SubscriptionInputError {
  nameEmpty,
  nameTooLong,
  priceEmpty,
  priceInvalid,
  priceTooManyDecimals,
  priceTooLarge,
  daysEmpty,
  daysTooSmall,
  daysTooLarge,
}

class SubscriptionFormViewModel extends ViewModel {
  SubscriptionFormViewModel({
    required SubscriptionRepository repository,
    required CurrencyRepository currency,
    required Clock clock,
    this.original,
  }) : _repository = repository,
       _clock = clock,
       _currency = original?.currency ?? currency.totalCurrency,
       _category = original?.category ?? SubscriptionCategory.entertainment,
       _billingCycle = original?.billingCycle ?? BillingCycle.monthly,
       _status = original?.status ?? SubscriptionStatus.active,
       _startDate = original?.startDate ?? clock();

  static const _maxNameLength = 50;
  static const _maxCustomCycleDays = 365;

  /// 料金の上限。円とドルで、だいたい同じ価値にする。
  static int maxPriceOf(Currency currency) => switch (currency) {
    Currency.jpy => 1000000,
    Currency.usd => 10000,
  };

  final SubscriptionRepository _repository;
  final Clock _clock;

  /// 編集するサブスク。新規追加なら null。
  final Subscription? original;

  Currency _currency;
  SubscriptionCategory _category;
  BillingCycle _billingCycle;
  SubscriptionStatus _status;
  DateTime _startDate;
  bool _isSaving = false;

  bool get isEditing => original != null;

  Currency get currency => _currency;

  SubscriptionCategory get category => _category;

  BillingCycle get billingCycle => _billingCycle;

  SubscriptionStatus get status => _status;

  DateTime get startDate => _startDate;

  DateTime get lastSelectableDate => _clock().add(const Duration(days: 365));

  bool get isSaving => _isSaving;

  void selectCurrency(Currency currency) {
    _currency = currency;
    notifyListeners();
  }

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

  SubscriptionInputError? validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return SubscriptionInputError.nameEmpty;
    if (name.length > _maxNameLength) return SubscriptionInputError.nameTooLong;
    return null;
  }

  SubscriptionInputError? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return SubscriptionInputError.priceEmpty;
    }
    final price = double.tryParse(value);
    if (price == null || price <= 0) return SubscriptionInputError.priceInvalid;
    if (price > maxPriceOf(_currency)) {
      return SubscriptionInputError.priceTooLarge;
    }
    if (_isUnchanged(price)) return null;
    if (!_currency.allowsDecimalsOf(value)) {
      return SubscriptionInputError.priceTooManyDecimals;
    }
    return null;
  }

  /// 前の版では円でも小数を保存できたので、触っていない金額はそのまま通す。
  bool _isUnchanged(double price) =>
      price == original?.price && _currency == original?.currency;

  SubscriptionInputError? validateCustomCycleDays(String? value) {
    if (_billingCycle != BillingCycle.custom) return null;
    if (value == null || value.trim().isEmpty) {
      return SubscriptionInputError.daysEmpty;
    }
    final days = int.tryParse(value);
    if (days == null || days < 1) return SubscriptionInputError.daysTooSmall;
    if (days > _maxCustomCycleDays) return SubscriptionInputError.daysTooLarge;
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
    return SubscriptionDraft(
      name: name,
      price: price,
      currency: _currency,
      billingCycle: _billingCycle,
      customCycleDays: _billingCycle == BillingCycle.custom
          ? customCycleDays
          : null,
      startDate: _startDate,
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
