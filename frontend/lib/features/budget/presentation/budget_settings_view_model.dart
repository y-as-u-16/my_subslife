import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/features/budget/domain/budget_repository.dart';

class BudgetSettingsViewModel extends ViewModel {
  BudgetSettingsViewModel({required BudgetRepository repository})
    : _repository = repository {
    listenTo(repository.changes);
  }

  final BudgetRepository _repository;
  bool _isEditing = false;

  /// スライダーを動かし始めてから、保存が終わるまでの位置。
  double? _previewThreshold;

  double get monthlyBudget => _repository.settings.monthlyBudget;

  bool get isNotificationEnabled => _repository.settings.isNotificationEnabled;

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

  Future<void> setNotificationEnabled(bool isEnabled) =>
      _repository.setNotificationEnabled(isEnabled: isEnabled);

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

  void _setEditing(bool isEditing) {
    _isEditing = isEditing;
    notifyListeners();
  }
}
