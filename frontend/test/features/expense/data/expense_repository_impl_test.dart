import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/database/app_database.dart';
import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/features/expense/data/expense_mapper.dart';
import 'package:subslife/features/expense/data/expense_repository_impl.dart';
import 'package:subslife/features/expense/data/expense_sqlite_service.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';

import '../../../support/legacy_database.dart';
import '../../../support/samples.dart';

void main() {
  final now = DateTime(2025, 3, 4, 5, 6, 7);
  late LegacyDatabase legacy;
  late AppDatabase database;
  late ExpenseRepositoryImpl repository;

  setUp(() async {
    legacy = await LegacyDatabase.prepare();
    database = AppDatabase();
    repository = ExpenseRepositoryImpl(
      service: ExpenseSqliteService(database),
      clock: () => now,
      generateId: () => 'new-id',
    );
  });

  tearDown(() async {
    await database.close();
    legacy.dispose();
  });

  test('組み替え前の版で作ったデータを、新しい日付から順に読める', () async {
    await legacy.create(
      expenses: [
        expenseRow(id: 'old', date: '2025-01-01T00:00:00.000'),
        expenseRow(
          id: 'new',
          category: 'unknown',
          date: '2025-02-01T09:30:00.000',
          isSubscription: 1,
          subscriptionId: 'sub-1',
          aiSuggested: 1,
        ),
      ],
    );

    await repository.load();

    final [newer, older] = repository.snapshot.items;
    expect(newer.id, 'new');
    expect(newer.category, ExpenseCategory.other);
    expect(newer.date, DateTime(2025, 2, 1, 9, 30));
    expect(newer.isSubscription, isTrue);
    expect(newer.subscriptionId, 'sub-1');
    expect(newer.aiSuggested, isTrue);
    expect(older.isSubscription, isFalse);
    expect(older.amount, 1200);
    expect(older.description, 'ランチ');
  });

  test('真偽値は true / false で保存されていても読める', () {
    final map = {...expenseToMap(expense()), 'isSubscription': true};
    expect(expenseFromMap(map).isSubscription, isTrue);
    expect(
      expenseFromMap({...map, 'isSubscription': null}).isSubscription,
      isFalse,
    );
  });

  test('追加すると、id と作成日時を付けて DB と正本の両方に入る', () async {
    await repository.add(expenseDraft());

    expect(repository.snapshot.items.single.id, 'new-id');
    expect((await legacy.rows('expense_entries')).single, {
      'id': 'new-id',
      'amount': 800.0,
      'category': 'transport',
      'description': '電車',
      'date': '2025-02-03T08:30:00.000',
      'isSubscription': 0,
      'subscriptionId': null,
      'aiSuggested': 0,
      'createdAt': now.toIso8601String(),
    });
  });

  test('更新しても、フォームに無い項目は残る', () async {
    await legacy.create(
      expenses: [expenseRow(subscriptionId: 'sub-1', aiSuggested: 1)],
    );
    await repository.load();

    await repository.update(
      repository.snapshot.items.single,
      expenseDraft(amount: 999),
    );

    expect(repository.snapshot.items.single.amount, 999);
    final row = (await legacy.rows('expense_entries')).single;
    expect(row['amount'], 999);
    expect(row['subscriptionId'], 'sub-1');
    expect(row['aiSuggested'], 1);
    expect(row['createdAt'], '2025-01-20T12:00:00.000');
  });

  test('更新すると、選んだものだけが変わる', () async {
    await legacy.create(
      expenses: [
        expenseRow(),
        expenseRow(id: 'exp-2', amount: 50),
      ],
    );
    await repository.load();

    await repository.update(
      repository.snapshot.items.firstWhere((item) => item.id == 'exp-1'),
      expenseDraft(amount: 999),
    );

    final rows = await legacy.rows('expense_entries');
    expect(
      {for (final row in rows) row['id']: row['amount']},
      {'exp-1': 999, 'exp-2': 50},
    );
    expect(
      {for (final item in repository.snapshot.items) item.id: item.amount},
      {'exp-1': 999, 'exp-2': 50},
    );
  });

  test('削除すると、選んだものだけが消える', () async {
    await legacy.create(
      expenses: [
        expenseRow(),
        expenseRow(id: 'exp-2'),
      ],
    );
    await repository.load();

    await repository.delete('exp-1');

    expect(repository.snapshot.items.single.id, 'exp-2');
    expect((await legacy.rows('expense_entries')).single['id'], 'exp-2');
  });

  test('保存に失敗すると、正本を変えずに例外を投げる', () async {
    await legacy.create(expenses: [expenseRow()]);
    await repository.load();
    await legacy.execute('ALTER TABLE expense_entries RENAME TO hidden');

    await expectLater(repository.delete('exp-1'), throwsA(isA<Exception>()));

    expect(repository.snapshot.items, hasLength(1));
    expect(repository.snapshot.failure?.operation, RepositoryOperation.delete);
    repository.clearFailure();
    expect(repository.snapshot.failure, isNull);
  });
}
