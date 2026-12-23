import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/features/expense/domain/expense_draft.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';

/// 支出の正本。
///
/// [load] の失敗は [snapshot] で伝える。追加・更新・削除の失敗は例外で伝え、
/// [snapshot] は変えない。
abstract interface class ExpenseRepository {
  RepositorySnapshot<ExpenseEntry> get snapshot;

  Stream<RepositorySnapshot<ExpenseEntry>> get changes;

  Future<void> load();

  Future<void> add(ExpenseDraft draft);

  Future<void> update(ExpenseEntry original, ExpenseDraft draft);

  Future<void> delete(String id);
}
