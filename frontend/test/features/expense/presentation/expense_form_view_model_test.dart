import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_form_view_model.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/samples.dart';

void main() {
  late FakeExpenseRepository repository;
  late FakeCurrencyRepository currency;
  final now = DateTime(2025, 1, 20, 9, 30);

  ExpenseFormViewModel create({ExpenseEntry? original}) => ExpenseFormViewModel(
    repository: repository,
    currency: currency,
    clock: () => now,
    original: original,
  );

  setUp(() {
    repository = FakeExpenseRepository();
    currency = FakeCurrencyRepository();
  });

  test('新規追加は、その他・今で始まり、明日まで選べる', () {
    final viewModel = create();

    expect(viewModel.isEditing, isFalse);
    expect(viewModel.category, ExpenseCategory.other);
    expect(viewModel.date, now);
    expect(viewModel.lastSelectableDate, DateTime(2025, 1, 21, 9, 30));
  });

  test('編集は、元の支出の値で始まる', () {
    final viewModel = create(original: expense(date: DateTime(2024, 5, 6)));

    expect(viewModel.isEditing, isTrue);
    expect(viewModel.category, ExpenseCategory.food);
    expect(viewModel.date, DateTime(2024, 5, 6));
  });

  test('日付だけを選ぶと時刻は残り、時刻も選べば両方変わる', () {
    final viewModel = create()..selectDate(DateTime(2025, 1, 3));
    expect(viewModel.date, DateTime(2025, 1, 3, 9, 30));

    viewModel.selectDate(DateTime(2025, 1, 4), hour: 18, minute: 5);
    expect(viewModel.date, DateTime(2025, 1, 4, 18, 5));
  });

  test('金額は 0 円より大きく 1,000 万円以下', () {
    final viewModel = create();

    expect(viewModel.validateAmount(null), ExpenseInputError.amountEmpty);
    expect(viewModel.validateAmount(' '), ExpenseInputError.amountEmpty);
    expect(viewModel.validateAmount('abc'), ExpenseInputError.amountInvalid);
    expect(viewModel.validateAmount('0'), ExpenseInputError.amountInvalid);
    expect(viewModel.validateAmount('10000000'), isNull);
    expect(
      viewModel.validateAmount('10000001'),
      ExpenseInputError.amountTooLarge,
    );
  });

  test('合計の通貨がドルなら、小数 2 桁まで・10 万ドル以下になる', () {
    currency.totalCurrency = Currency.usd;
    final viewModel = create();

    expect(viewModel.currency, Currency.usd);
    expect(viewModel.validateAmount('9.99'), isNull);
    expect(viewModel.validateAmount('100000'), isNull);
    expect(
      viewModel.validateAmount('9.999'),
      ExpenseInputError.amountTooManyDecimals,
    );
    expect(
      viewModel.validateAmount('100001'),
      ExpenseInputError.amountTooLarge,
    );
  });

  test('通貨を変える前の金額は、触らなければそのまま保存できる', () {
    final cents = create(original: expense(amount: 9.99));
    expect(cents.validateAmount('9.99'), isNull);
    expect(
      cents.validateAmount('9.98'),
      ExpenseInputError.amountTooManyDecimals,
    );

    currency.totalCurrency = Currency.usd;
    expect(
      create(original: expense(amount: 5000000)).validateAmount('5000000'),
      isNull,
    );
  });

  test('説明は 1〜100 文字', () {
    final viewModel = create();

    expect(
      viewModel.validateDescription(null),
      ExpenseInputError.descriptionEmpty,
    );
    expect(
      viewModel.validateDescription(' '),
      ExpenseInputError.descriptionEmpty,
    );
    expect(viewModel.validateDescription('あ' * 100), isNull);
    expect(
      viewModel.validateDescription('あ' * 101),
      ExpenseInputError.descriptionTooLong,
    );
  });

  test('選んだ内容で追加する', () async {
    final viewModel = create()..selectCategory(ExpenseCategory.medical);

    await viewModel.save(amount: '800', description: ' 薬 ');

    final draft = repository.added.single;
    expect(draft.amount, 800);
    expect(draft.category, ExpenseCategory.medical);
    expect(draft.description, '薬');
    expect(draft.date, now);
  });

  test('編集は、元の支出を更新する', () async {
    final original = expense();

    await create(
      original: original,
    ).save(amount: '900', description: original.description);

    expect(repository.added, isEmpty);
    expect(repository.updated.single.$1, same(original));
    expect(repository.updated.single.$2.amount, 900);
  });

  test('保存している間だけ、保存中とする', () async {
    final gate = repository.gate = Completer<void>();
    final viewModel = create();

    final saving = viewModel.save(amount: '800', description: '薬');
    expect(viewModel.isSaving, isTrue);

    gate.complete();
    await saving;
    expect(viewModel.isSaving, isFalse);
  });

  test('保存に失敗すると例外を投げ、直ればやり直せる', () async {
    repository.error = '書き込めない';
    final viewModel = create();

    await expectLater(
      viewModel.save(amount: '800', description: '薬'),
      throwsException,
    );
    expect(viewModel.isSaving, isFalse);

    repository.error = null;
    await viewModel.save(amount: '800', description: '薬');
    expect(repository.added, hasLength(1));
  });
}
