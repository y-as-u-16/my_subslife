import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/features/budget/domain/budget_repository.dart';
import 'package:subslife/features/currency/domain/currency_repository.dart';

class BudgetSettingsViewModel extends ViewModel {
  BudgetSettingsViewModel({
    required BudgetRepository repository,
    required CurrencyRepository currency,
  }) : _repository = repository,
       _currency = currency,
       _editingCurrency = currency.totalCurrency {
    listenTo(repository.changes);
    listenTo(currency.changes, onChange: _closeEditingOfOldCurrency);
  }

  final BudgetRepository _repository;
  final CurrencyRepository _currency;
  Currency _editingCurrency;
  bool _isEditing = false;

  /// スライダーを動かし始めてから、保存が終わるまでの位置。
  double? _previewThreshold;

  /// 予算の通貨。合計の通貨と同じ。
  Currency get currency => _currency.totalCurrency;

  Money get monthlyBudget => Money(
    _repository.settings.copyWith(currency: currency).monthlyBudget,
    currency,
  );

  /// スライダーの位置。指を離すまでは保存しない。
  double get warningThreshold =>
      _previewThreshold ?? _repository.settings.warningThreshold;

  bool get isEditing => _isEditing;

  void startEditing() => _setEditing(true);

  void cancelEditing() => _setEditing(false);

  /// 桁区切りのカンマを含む入力を読む。金額として読めなければ null。
  double? parseBudget(String input) {
    final budget = double.tryParse(input.replaceAll(',', ''));
    return budget == null || budget < 0 ? null : budget;
  }

  Future<void> saveBudget(double budget) async {
    await _repository.setMonthlyBudget(budget);
    _setEditing(false);
  }

  Future<void> applyPreset(double budget) =>
      _repository.setMonthlyBudget(budget);

  void previewWarningThreshold(double threshold) {
    _previewThreshold = threshold;
    notifyListeners();
  }

  /// 保存できなければ、保存済みの割合に戻して例外を投げる。
  Future<void> saveWarningThreshold(double threshold) async {
    try {
      await _repository.setWarningThreshold(threshold);
    } finally {
      // 保存を待つ間にまた動かし始めていたら、その位置を残す。
      if (_previewThreshold == threshold) {
        _previewThreshold = null;
        notifyListeners();
      }
    }
  }

  /// 入力の途中で通貨が変わったら閉じる。残すと、同じ数字が別の通貨の予算になる。
  void _closeEditingOfOldCurrency() {
    if (_editingCurrency == currency) return;
    _editingCurrency = currency;
    _isEditing = false;
  }

  void _setEditing(bool isEditing) {
    _isEditing = isEditing;
    notifyListeners();
  }
}
