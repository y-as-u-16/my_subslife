import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/database/app_database.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/subscription/data/subscription_repository_impl.dart';
import 'package:subslife/features/subscription/data/subscription_sqlite_service.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

import '../../../support/legacy_database.dart';
import '../../../support/samples.dart';

void main() {
  final now = DateTime(2025, 3, 4, 5, 6, 7);
  late LegacyDatabase legacy;
  late AppDatabase database;
  late SubscriptionRepositoryImpl repository;

  setUp(() async {
    legacy = await LegacyDatabase.prepare();
    database = AppDatabase();
    repository = SubscriptionRepositoryImpl(
      service: SubscriptionSqliteService(database),
      clock: () => now,
      generateId: () => 'new-id',
    );
  });

  tearDown(() async {
    await database.close();
    legacy.dispose();
  });

  test('組み替え前の版で作ったデータを、すべての項目について読める', () async {
    await legacy.create(
      subscriptions: [
        subscriptionRow(
          billingCycle: 'custom',
          customCycleDays: 14,
          category: 'work',
          status: 'trial',
          memo: '家族プラン',
        ),
      ],
    );

    await repository.load();

    final item = repository.snapshot.items.single;
    expect(item.id, 'sub-1');
    expect(item.name, 'Netflix');
    expect(item.price, 1490);
    expect(item.currency, Currency.jpy);
    expect(item.billingCycle, BillingCycle.custom);
    expect(item.customCycleDays, 14);
    expect(item.startDate, DateTime.parse('2025-01-15T10:20:30.123456'));
    expect(item.category, SubscriptionCategory.work);
    expect(item.status, SubscriptionStatus.trial);
    expect(item.memo, '家族プラン');
  });

  test('知らない値は、既定の種類として読む', () async {
    await legacy.create(
      subscriptions: [
        subscriptionRow(
          billingCycle: 'weekly',
          category: 'unknown',
          status: 'paused',
        ),
      ],
    );

    await repository.load();

    final item = repository.snapshot.items.single;
    expect(item.billingCycle, BillingCycle.monthly);
    expect(item.category, SubscriptionCategory.other);
    expect(item.status, SubscriptionStatus.active);
    expect(item.memo, isNull);
  });

  test('追加すると、id と日時を付けて DB と正本の両方に入る', () async {
    await repository.add(subscriptionDraft(memo: 'メモ'));

    expect(repository.snapshot.items.single.id, 'new-id');
    final row = (await legacy.rows('subscriptions')).single;
    expect(row, {
      'id': 'new-id',
      'name': 'Netflix',
      'price': 1490.0,
      'currency': 'JPY',
      'billingCycle': 'custom',
      'customCycleDays': 14,
      'startDate': '2025-01-15T00:00:00.000',
      // 保存した 3/4 から見た、1/15 から 14 日ごとの次の日。
      'nextBillingDate': '2025-03-12T00:00:00.000',
      'category': 'work',
      'status': 'trial',
      'memo': 'メモ',
      'createdAt': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
    });
  });

  test('ドルの料金を、セントまでそのまま保存して読める', () async {
    await repository.add(
      subscriptionDraft(price: 9.99, currency: Currency.usd),
    );
    final row = (await legacy.rows('subscriptions')).single;
    expect(row['price'], 9.99);
    expect(row['currency'], 'USD');

    await repository.load();
    final item = repository.snapshot.items.single;
    expect(item.price, 9.99);
    expect(item.currency, Currency.usd);

    await repository.update(
      item,
      subscriptionDraft(price: 9.99, currency: Currency.usd),
    );
    expect((await legacy.rows('subscriptions')).single['currency'], 'USD');
  });

  test('一覧は、登録した順のまま並ぶ', () async {
    await legacy.create(
      subscriptions: [
        subscriptionRow(id: 'z', name: 'Zoom'),
        subscriptionRow(id: 'a', name: 'Apple', price: 100),
      ],
    );
    await repository.load();
    await repository.add(subscriptionDraft(name: 'Hulu'));
    expect(repository.snapshot.items.map((item) => item.id), [
      'z',
      'a',
      'new-id',
    ]);

    await repository.load();
    expect(repository.snapshot.items.map((item) => item.id), [
      'z',
      'a',
      'new-id',
    ]);
  });

  test('更新すると、作成日時を残し、消したメモは空になる', () async {
    await legacy.create(subscriptions: [subscriptionRow(memo: '古いメモ')]);
    await repository.load();

    await repository.update(
      repository.snapshot.items.single,
      subscriptionDraft(name: 'Hulu'),
    );

    expect(repository.snapshot.items.single.name, 'Hulu');
    final row = (await legacy.rows('subscriptions')).single;
    expect(row['name'], 'Hulu');
    expect(row['memo'], isNull);
    expect(row['createdAt'], '2025-01-15T10:20:30.123456');
    expect(row['updatedAt'], now.toIso8601String());
  });

  test('更新すると、選んだものだけが変わる', () async {
    await legacy.create(
      subscriptions: [
        subscriptionRow(),
        subscriptionRow(id: 'sub-2', name: 'GitHub'),
      ],
    );
    await repository.load();

    await repository.update(
      repository.snapshot.items.first,
      subscriptionDraft(name: 'Hulu'),
    );

    final rows = await legacy.rows('subscriptions');
    expect(
      {for (final row in rows) row['id']: row['name']},
      {'sub-1': 'Hulu', 'sub-2': 'GitHub'},
    );
    expect(repository.snapshot.items.map((item) => item.name), [
      'Hulu',
      'GitHub',
    ]);
  });

  test('削除すると、選んだものだけが消える', () async {
    await legacy.create(
      subscriptions: [
        subscriptionRow(),
        subscriptionRow(id: 'sub-2'),
      ],
    );
    await repository.load();

    await repository.delete('sub-1');

    expect(repository.snapshot.items.single.id, 'sub-2');
    expect((await legacy.rows('subscriptions')).single['id'], 'sub-2');
  });

  test('保存に失敗すると例外を投げ、直ったあとはやり直せる', () async {
    await legacy.create(subscriptions: [subscriptionRow()]);
    await repository.load();
    await legacy.execute('ALTER TABLE subscriptions RENAME TO hidden');

    await expectLater(
      repository.add(subscriptionDraft()),
      throwsA(isA<Exception>()),
    );
    expect(repository.snapshot.items, hasLength(1));
    expect(repository.snapshot.isLoadFailed, isFalse);

    await repository.load();
    expect(repository.snapshot.isLoadFailed, isTrue);

    await legacy.execute('ALTER TABLE hidden RENAME TO subscriptions');
    await repository.load();
    await repository.add(subscriptionDraft());
    expect(repository.snapshot.isLoadFailed, isFalse);
    expect(await legacy.rows('subscriptions'), hasLength(2));
  });
}
