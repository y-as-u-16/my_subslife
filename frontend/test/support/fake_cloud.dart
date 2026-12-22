import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/settings/data/cloud_sync_service.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

class FakeCloud implements CloudSyncService {
  bool canSignIn = true;
  bool canUpload = true;
  final uploads = <(List<Subscription>, List<ExpenseEntry>)>[];

  @override
  bool isSignedIn = false;

  @override
  Future<void> signIn() async {
    if (!canSignIn) throw Exception('圏外');
    isSignedIn = true;
  }

  @override
  Future<void> upload({
    required List<Subscription> subscriptions,
    required List<ExpenseEntry> expenses,
  }) async {
    if (!canUpload) throw Exception('送れない');
    uploads.add((subscriptions, expenses));
  }
}
