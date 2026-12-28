import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/features/currency/domain/currency_repository.dart';
import 'package:subslife/features/expense/domain/expense_draft.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';

/// 入力が保存できない理由。文にするのは画面の側。
enum ExpenseInputError {
  amountEmpty,
  amountInvalid,
  amountTooManyDecimals,
  amountTooLarge,
  descriptionEmpty,
  descriptionTooLong,
}

class ExpenseFormViewModel extends ViewModel {
  ExpenseFormViewModel({
    required ExpenseRepository repository,
    required CurrencyRepository currency,
    required Clock clock,
    this.original,
  }) : _repository = repository,
       currency = currency.totalCurrency,
       _clock = clock,
       _category = original?.category ?? ExpenseCategory.other,
       _date = original?.date ?? clock();

  static const _maxDescriptionLength = 100;

  /// 金額の上限。円とドルで、だいたい同じ価値にする。
  static int maxAmountOf(Currency currency) => switch (currency) {
    Currency.jpy => 10000000,
    Currency.usd => 100000,
  };

  final ExpenseRepository _repository;
  final Clock _clock;

  /// 編集する支出。新規追加なら null。
  final ExpenseEntry? original;

  /// 支出は、合計の通貨で入力する。
  final Currency currency;

  ExpenseCategory _category;
  DateTime _date;
  bool _isSaving = false;

  bool get isEditing => original != null;

  ExpenseCategory get category => _category;

  DateTime get date => _date;

  DateTime get lastSelectableDate => _clock().add(const Duration(days: 1));

  bool get isSaving => _isSaving;

  void selectCategory(ExpenseCategory category) {
    _category = category;
    notifyListeners();
  }

  /// 時刻を選ばなかったときは、今の時刻のまま日付だけを変える。
  void selectDate(DateTime day, {int? hour, int? minute}) {
    _date = DateTime(
      day.year,
      day.month,
      day.day,
      hour ?? _date.hour,
      minute ?? _date.minute,
    );
    notifyListeners();
  }

  ExpenseInputError? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return ExpenseInputError.amountEmpty;
    }
    final amount = double.tryParse(value);
    if (amount == null || amount <= 0) return ExpenseInputError.amountInvalid;
    // 合計の通貨を変えると、入力済みの金額が、新しい通貨の桁数や上限に合わなくなることがある。
    if (amount == original?.amount) return null;
    if (amount > maxAmountOf(currency)) return ExpenseInputError.amountTooLarge;
    if (!currency.allowsDecimalsOf(value)) {
      return ExpenseInputError.amountTooManyDecimals;
    }
    return null;
  }

  ExpenseInputError? validateDescription(String? value) {
    final description = value?.trim() ?? '';
    if (description.isEmpty) return ExpenseInputError.descriptionEmpty;
    if (description.length > _maxDescriptionLength) {
      return ExpenseInputError.descriptionTooLong;
    }
    return null;
  }

  /// 検証を通った入力を保存する。保存できなければ例外を投げる。
  Future<void> save({
    required String amount,
    required String description,
  }) async {
    _setSaving(true);
    try {
      final draft = ExpenseDraft(
        amount: double.parse(amount),
        category: _category,
        description: description.trim(),
        date: _date,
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

  void _setSaving(bool isSaving) {
    _isSaving = isSaving;
    notifyListeners();
  }
}
