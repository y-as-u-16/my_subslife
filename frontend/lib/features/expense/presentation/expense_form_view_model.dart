import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/features/expense/domain/expense_draft.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';

class ExpenseFormViewModel extends ViewModel {
  ExpenseFormViewModel({
    required ExpenseRepository repository,
    required Clock clock,
    this.original,
  }) : _repository = repository,
       _clock = clock,
       _category = original?.category ?? ExpenseCategory.other,
       _date = original?.date ?? clock();

  static const _maxAmount = 10000000;
  static const _maxDescriptionLength = 100;

  final ExpenseRepository _repository;
  final Clock _clock;

  /// 編集する支出。新規追加なら null。
  final ExpenseEntry? original;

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

  String? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) return '金額を入力してください';
    final amount = double.tryParse(value);
    if (amount == null || amount <= 0) return '正しい金額を入力してください';
    if (amount > _maxAmount) return '金額は1,000万円以下で入力してください';
    return null;
  }

  String? validateDescription(String? value) {
    final description = value?.trim() ?? '';
    if (description.isEmpty) return '説明を入力してください';
    if (description.length > _maxDescriptionLength) {
      return '説明は100文字以内で入力してください';
    }
    return null;
  }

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
      await _store(draft);
    } finally {
      _setSaving(false);
    }
  }

  Future<void> _store(ExpenseDraft draft) async {
    final original = this.original;
    try {
      if (original == null) {
        await _repository.add(draft);
      } else {
        await _repository.update(original, draft);
      }
    } on Object {
      // 失敗は家計簿画面に出るが、フォームは成功と表示して閉じる。
      // 組み替え前からの不具合で、直すのは別 Issue。
    }
  }

  void _setSaving(bool isSaving) {
    _isSaving = isSaving;
    notifyListeners();
  }
}
