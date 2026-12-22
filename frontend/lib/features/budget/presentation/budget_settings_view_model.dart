import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/features/budget/domain/budget_repository.dart';

class BudgetSettingsViewModel extends ViewModel {
  BudgetSettingsViewModel({required BudgetRepository repository})
    : _repository = repository {
    listenTo(repository.changes);
  }

  static const _initialWarningThreshold = 0.8;

  final BudgetRepository _repository;
  bool _isEditing = false;
  double _warningThreshold = _initialWarningThreshold;

  double get monthlyBudget => _repository.settings.monthlyBudget;

  bool get isNotificationEnabled => _repository.settings.isNotificationEnabled;

  /// スライダーの位置。指を離すまでは保存しない。
  double get warningThreshold => _warningThreshold;

  bool get isEditing => _isEditing;

  /// 保存した割合を取り込む。画面には伝えないので、次に描き直すまで 80% と出る。
  ///
  /// 組み替え前からの動きをそのまま残しているもので、直すのは別 Issue。
  void restoreWarningThreshold() =>
      _warningThreshold = _repository.settings.warningThreshold;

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
    _warningThreshold = threshold;
    notifyListeners();
  }

  Future<void> saveWarningThreshold(double threshold) =>
      _repository.setWarningThreshold(threshold);

  void _setEditing(bool isEditing) {
    _isEditing = isEditing;
    notifyListeners();
  }
}
