import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

/// 同期先のクラウド。Firebase を起動せずにテストできるよう切り離している。
abstract interface class CloudSyncService {
  bool get isSignedIn;

  Future<void> signIn();

  Future<void> upload({
    required List<Subscription> subscriptions,
    required List<ExpenseEntry> expenses,
  });
}
