import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/core/database/database_service.dart';

/// 家計簿管理用Provider
class ExpenseProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final Uuid _uuid = const Uuid();

  List<ExpenseEntry> _expenses = [];
  bool _isLoading = false;
  String? _errorMessage;
  DateTime _selectedMonth = DateTime.now();

  // Getters
  List<ExpenseEntry> get expenses => _expenses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get selectedMonth => _selectedMonth;

  /// 選択された月の支出を取得
  List<ExpenseEntry> get monthlyExpenses {
    final startDate = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final endDate = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);

    return _expenses.where((expense) {
      return expense.date.isAfter(
            startDate.subtract(const Duration(days: 1)),
          ) &&
          expense.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  /// 選択された月の合計支出額
  double get monthlyTotal {
    return monthlyExpenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  /// カテゴリ別の月間支出額
  Map<ExpenseCategory, double> get monthlyAmountByCategory {
    final result = <ExpenseCategory, double>{};
    for (final category in ExpenseCategory.values) {
      result[category] = monthlyExpenses
          .where((expense) => expense.category == category)
          .fold(0.0, (sum, expense) => sum + expense.amount);
    }
    return result;
  }

  /// サブスク以外の支出
  List<ExpenseEntry> get nonSubscriptionExpenses {
    return monthlyExpenses.where((expense) => !expense.isSubscription).toList();
  }

  /// サブスク支出
  List<ExpenseEntry> get subscriptionExpenses {
    return monthlyExpenses.where((expense) => expense.isSubscription).toList();
  }

  /// 手入力支出の合計
  double get manualExpenseTotal {
    return nonSubscriptionExpenses.fold(
      0.0,
      (sum, expense) => sum + expense.amount,
    );
  }

  /// サブスク支出の合計
  double get subscriptionExpenseTotal {
    return subscriptionExpenses.fold(
      0.0,
      (sum, expense) => sum + expense.amount,
    );
  }

  /// 指定された月の支出を取得（analytics_screenで使用）
  List<ExpenseEntry> getExpensesForMonth(DateTime month) {
    final startDate = DateTime(month.year, month.month, 1);
    final endDate = DateTime(month.year, month.month + 1, 0);

    return _expenses.where((expense) {
      return expense.date.isAfter(
            startDate.subtract(const Duration(days: 1)),
          ) &&
          expense.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  /// 指定された年の支出を取得（analytics_screenで使用）
  List<ExpenseEntry> getExpensesForYear(int year) {
    final startDate = DateTime(year, 1, 1);
    final endDate = DateTime(year, 12, 31);

    return _expenses.where((expense) {
      return expense.date.isAfter(
            startDate.subtract(const Duration(days: 1)),
          ) &&
          expense.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  /// 指定された年の月別支出合計を取得
  Map<int, double> getMonthlyTotalsForYear(int year) {
    final result = <int, double>{};

    for (int month = 1; month <= 12; month++) {
      final monthlyExpenses = getExpensesForMonth(DateTime(year, month));
      result[month] = monthlyExpenses.fold(
        0.0,
        (sum, expense) => sum + expense.amount,
      );
    }

    return result;
  }

  /// 指定された年の年間合計支出額
  double getYearlyTotal(int year) {
    final yearlyExpenses = getExpensesForYear(year);
    return yearlyExpenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  /// 指定された年のカテゴリ別年間支出額
  Map<ExpenseCategory, double> getYearlyAmountByCategory(int year) {
    final result = <ExpenseCategory, double>{};
    final yearlyExpenses = getExpensesForYear(year);

    for (final category in ExpenseCategory.values) {
      result[category] = yearlyExpenses
          .where((expense) => expense.category == category)
          .fold(0.0, (sum, expense) => sum + expense.amount);
    }
    return result;
  }

  /// 初期化
  Future<void> initialize() async {
    await loadExpenses();
  }

  /// すべての支出を読み込み
  Future<void> loadExpenses() async {
    _setLoading(true);
    _clearError();

    try {
      _expenses = await _databaseService.getAllExpenseEntries();
      notifyListeners();
    } catch (e) {
      _setError('支出データの読み込みに失敗しました: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// 特定の月の支出を読み込み
  Future<void> loadMonthlyExpenses(DateTime month) async {
    _selectedMonth = DateTime(month.year, month.month, 1);
    _setLoading(true);
    _clearError();

    try {
      final startDate = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
      final endDate = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + 1,
        0,
      );

      final monthlyData = await _databaseService.getExpenseEntriesInDateRange(
        startDate,
        endDate,
      );

      // 既存のデータと統合（重複を避けて）
      for (final entry in monthlyData) {
        if (!_expenses.any((existing) => existing.id == entry.id)) {
          _expenses.add(entry);
        }
      }

      notifyListeners();
    } catch (e) {
      _setError('月間支出データの読み込みに失敗しました: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// 支出エントリーを追加
  Future<bool> addExpense({
    required double amount,
    required ExpenseCategory category,
    required String description,
    DateTime? date,
    bool isSubscription = false,
    String? subscriptionId,
    bool aiSuggested = false,
  }) async {
    _clearError();

    try {
      final expense = ExpenseEntry(
        id: _uuid.v4(),
        amount: amount,
        category: category,
        description: description,
        date: date ?? DateTime.now(),
        isSubscription: isSubscription,
        subscriptionId: subscriptionId,
        aiSuggested: aiSuggested,
        createdAt: DateTime.now(),
      );

      await _databaseService.insertExpenseEntry(expense);
      _expenses.add(expense);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('支出の追加に失敗しました: $e');
      return false;
    }
  }

  /// サブスクリプション由来の支出を追加
  Future<bool> addSubscriptionExpense({
    required double amount,
    required String description,
    required String subscriptionId,
    DateTime? date,
  }) async {
    return await addExpense(
      amount: amount,
      category: ExpenseCategory.subscription,
      description: description,
      date: date,
      isSubscription: true,
      subscriptionId: subscriptionId,
    );
  }

  /// 支出エントリーを更新
  Future<bool> updateExpense(ExpenseEntry updatedExpense) async {
    _clearError();

    try {
      await _databaseService.updateExpenseEntry(updatedExpense);

      final index = _expenses.indexWhere(
        (expense) => expense.id == updatedExpense.id,
      );
      if (index != -1) {
        _expenses[index] = updatedExpense;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError('支出の更新に失敗しました: $e');
      return false;
    }
  }

  /// 支出エントリーを削除
  Future<bool> deleteExpense(String id) async {
    _clearError();

    try {
      await _databaseService.deleteExpenseEntry(id);
      _expenses.removeWhere((expense) => expense.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('支出の削除に失敗しました: $e');
      return false;
    }
  }

  /// 選択された月を変更
  void changeSelectedMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month, 1);
    notifyListeners();
    // 必要に応じて該当月のデータを読み込み
    loadMonthlyExpenses(_selectedMonth);
  }

  /// 次の月に移動
  void nextMonth() {
    final nextMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + 1,
      1,
    );
    changeSelectedMonth(nextMonth);
  }

  /// 前の月に移動
  void previousMonth() {
    final previousMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month - 1,
      1,
    );
    changeSelectedMonth(previousMonth);
  }

  /// 今月に戻る
  void goToCurrentMonth() {
    changeSelectedMonth(DateTime.now());
  }

  /// 特定の期間の支出統計を取得
  Future<Map<String, double>> getExpenseStatistics(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      return await _databaseService.getMonthlyExpenseTotal(
        startDate.year,
        startDate.month,
      );
    } catch (e) {
      _setError('支出統計の取得に失敗しました: $e');
      return {};
    }
  }

  /// ローディング状態を設定
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// エラーメッセージを設定
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// エラーメッセージをクリア
  void _clearError() {
    _errorMessage = null;
  }

  /// エラーメッセージをクリア（外部からの呼び出し用）
  void clearError() {
    _clearError();
    notifyListeners();
  }
}
