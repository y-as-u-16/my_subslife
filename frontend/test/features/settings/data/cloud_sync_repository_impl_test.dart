import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/core/database/app_database.dart';
import 'package:subslife/features/expense/data/expense_sqlite_service.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/settings/data/cloud_sync_repository_impl.dart';
import 'package:subslife/features/settings/data/cloud_sync_service.dart';
import 'package:subslife/features/subscription/data/subscription_sqlite_service.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

import '../../../support/legacy_database.dart';

class _FakeCloud implements CloudSyncService {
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

void main() {
  late LegacyDatabase legacy;
  late AppDatabase database;
  late _FakeCloud cloud;
  late CloudSyncRepositoryImpl repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    legacy = await LegacyDatabase.prepare();
    await legacy.create(
      subscriptions: [subscriptionRow()],
      expenses: [expenseRow()],
    );
    database = AppDatabase();
    cloud = _FakeCloud();
    repository = CloudSyncRepositoryImpl(
      cloud: cloud,
      subscriptions: SubscriptionSqliteService(database),
      expenses: ExpenseSqliteService(database),
    );
  });

  tearDown(() async {
    await database.close();
    legacy.dispose();
  });

  Future<bool?> savedSetting() async =>
      (await SharedPreferences.getInstance()).getBool('cloud_sync_enabled');

  test('設定が無ければ、ログインせずに無効のまま始まる', () async {
    await repository.initialize();

    expect(repository.isEnabled, isFalse);
    expect(cloud.isSignedIn, isFalse);
  });

  test('有効で保存されていれば、起動時にログインする', () async {
    SharedPreferences.setMockInitialValues({'cloud_sync_enabled': true});

    await repository.initialize();

    expect(repository.isSyncAvailable, isTrue);
    expect(cloud.uploads, isEmpty);
  });

  test('起動時にログインできなければ、同期を無効に戻して続ける', () async {
    SharedPreferences.setMockInitialValues({'cloud_sync_enabled': true});
    cloud.canSignIn = false;

    await repository.initialize();

    expect(repository.isEnabled, isFalse);
    expect(await savedSetting(), isFalse);
  });

  test('有効にすると、ログインして端末のデータを送る', () async {
    await repository.setEnabled(isEnabled: true);

    expect(await savedSetting(), isTrue);
    final (subscriptions, expenses) = cloud.uploads.single;
    expect(subscriptions.single.id, 'sub-1');
    expect(expenses.single.id, 'exp-1');
  });

  test('ログイン済みで有効にしたときは、すぐには送らない', () async {
    cloud.isSignedIn = true;
    await repository.setEnabled(isEnabled: true);
    expect(cloud.uploads, isEmpty);
  });

  test('有効にできないと例外を投げ、設定は有効のまま残る', () async {
    cloud.canSignIn = false;

    await expectLater(
      repository.setEnabled(isEnabled: true),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          '文言',
          contains('クラウド同期の有効化に失敗しました'),
        ),
      ),
    );

    expect(await savedSetting(), isTrue);
    expect(repository.isSyncAvailable, isFalse);
  });

  test('無効のあいだは、今すぐ同期しても送らない', () async {
    await repository.setEnabled(isEnabled: true);
    await repository.setEnabled(isEnabled: false);

    await repository.syncNow();

    expect(cloud.uploads, hasLength(1));
    expect(await savedSetting(), isFalse);
  });

  test('送信に失敗しても例外にはならず、次はやり直せる', () async {
    cloud.canUpload = false;
    await repository.setEnabled(isEnabled: true);
    expect(cloud.uploads, isEmpty);

    cloud.canUpload = true;
    await repository.syncNow();
    expect(cloud.uploads, hasLength(1));
  });
}
