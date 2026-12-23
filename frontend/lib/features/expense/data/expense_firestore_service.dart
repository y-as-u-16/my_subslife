import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:subslife/features/expense/data/expense_mapper.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';

/// 保存先は `users/{userId}/expense_entries/{id}`。
class ExpenseFirestoreService {
  const ExpenseFirestoreService(this._firestore);

  final FirebaseFirestore _firestore;

  void addToBatch(
    WriteBatch batch, {
    required String userId,
    required Iterable<ExpenseEntry> expenses,
  }) {
    final collection = _firestore
        .collection('users')
        .doc(userId)
        .collection('expense_entries');
    for (final expense in expenses) {
      batch.set(collection.doc(expense.id), expenseToMap(expense));
    }
  }
}
