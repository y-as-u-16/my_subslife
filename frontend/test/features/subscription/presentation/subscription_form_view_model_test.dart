import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_view_model.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/samples.dart';

void main() {
  late FakeSubscriptionRepository repository;
  final now = DateTime(2025, 1, 20, 9, 30);

  SubscriptionFormViewModel create({Subscription? original}) =>
      SubscriptionFormViewModel(
        repository: repository,
        clock: () => now,
        original: original,
      );

  Future<void> save(
    SubscriptionFormViewModel viewModel, {
    String customCycleDays = '',
    String memo = '',
  }) => viewModel.save(
    name: ' Netflix ',
    price: '1490',
    customCycleDays: customCycleDays,
    memo: memo,
  );

  setUp(() => repository = FakeSubscriptionRepository());

  group('最初の値', () {
    test('新規追加は、エンタメ・月額・契約中・今日で始まる', () {
      final viewModel = create();

      expect(viewModel.isEditing, isFalse);
      expect(viewModel.category, SubscriptionCategory.entertainment);
      expect(viewModel.billingCycle, BillingCycle.monthly);
      expect(viewModel.status, SubscriptionStatus.active);
      expect(viewModel.startDate, now);
      expect(viewModel.lastSelectableDate, DateTime(2026, 1, 20, 9, 30));
    });

    test('編集は、元のサブスクの値で始まる', () {
      final viewModel = create(
        original: subscription(
          category: SubscriptionCategory.work,
          billingCycle: BillingCycle.yearly,
          status: SubscriptionStatus.trial,
          startDate: DateTime(2024, 3, 4),
        ),
      );

      expect(viewModel.isEditing, isTrue);
      expect(viewModel.category, SubscriptionCategory.work);
      expect(viewModel.billingCycle, BillingCycle.yearly);
      expect(viewModel.status, SubscriptionStatus.trial);
      expect(viewModel.startDate, DateTime(2024, 3, 4));
    });
  });

  group('入力の検証', () {
    test('サービス名は 1〜50 文字', () {
      final viewModel = create();

      expect(viewModel.validateName(null), 'サービス名を入力してください');
      expect(viewModel.validateName('  '), 'サービス名を入力してください');
      expect(viewModel.validateName('あ' * 50), isNull);
      expect(viewModel.validateName('あ' * 51), 'サービス名は50文字以内で入力してください');
    });

    test('料金は 0 円より大きく 100 万円以下', () {
      final viewModel = create();

      expect(viewModel.validatePrice(null), '料金を入力してください');
      expect(viewModel.validatePrice(' '), '料金を入力してください');
      expect(viewModel.validatePrice('abc'), '正しい料金を入力してください');
      expect(viewModel.validatePrice('0'), '正しい料金を入力してください');
      expect(viewModel.validatePrice('1000000'), isNull);
      expect(viewModel.validatePrice('1000001'), '料金は100万円以下で入力してください');
    });

    test('周期の日数はカスタムのときだけ調べ、1〜365 日', () {
      final viewModel = create();
      expect(viewModel.validateCustomCycleDays(''), isNull);

      viewModel.selectBillingCycle(BillingCycle.custom);

      expect(viewModel.validateCustomCycleDays(null), '周期の日数を入力してください');
      expect(viewModel.validateCustomCycleDays(''), '周期の日数を入力してください');
      expect(viewModel.validateCustomCycleDays('0'), '1日以上の日数を入力してください');
      expect(viewModel.validateCustomCycleDays('x'), '1日以上の日数を入力してください');
      expect(viewModel.validateCustomCycleDays('365'), isNull);
      expect(viewModel.validateCustomCycleDays('366'), '365日以下で入力してください');
    });
  });

  group('保存', () {
    test('選んだ内容と、計算した次回請求日で追加する', () async {
      final viewModel = create()
        ..selectCategory(SubscriptionCategory.health)
        ..selectStatus(SubscriptionStatus.trial)
        ..selectStartDate(DateTime(2025, 1, 10));

      await save(viewModel);

      final draft = repository.added.single;
      expect(draft.name, 'Netflix');
      expect(draft.price, 1490);
      expect(draft.category, SubscriptionCategory.health);
      expect(draft.status, SubscriptionStatus.trial);
      expect(draft.startDate, DateTime(2025, 1, 10));
      expect(draft.nextBillingDate, DateTime(2025, 2, 10));
      expect(draft.memo, isNull);
    });

    test('カスタム周期の日数で次回請求日を決め、メモの前後の空白を除く', () async {
      final viewModel = create()
        ..selectBillingCycle(BillingCycle.custom)
        ..selectStartDate(DateTime(2025, 1, 10));

      await save(viewModel, customCycleDays: '14', memo: ' 家族 ');

      final draft = repository.added.single;
      expect(draft.customCycleDays, 14);
      expect(draft.nextBillingDate, DateTime(2025, 1, 24));
      expect(draft.memo, '家族');
    });

    test('カスタムをやめたら、入力の残った日数は保存しない', () async {
      await save(create(), customCycleDays: '14');

      expect(repository.added.single.customCycleDays, isNull);
    });

    test('編集は、元のサブスクを更新する', () async {
      final original = subscription();

      await save(create(original: original));

      expect(repository.added, isEmpty);
      expect(repository.updated.single.$1, same(original));
    });

    test('保存している間だけ、保存中とする', () async {
      final gate = repository.gate = Completer<void>();
      final viewModel = create();

      final saving = save(viewModel);
      expect(viewModel.isSaving, isTrue);

      gate.complete();
      await saving;
      expect(viewModel.isSaving, isFalse);
    });

    test('失敗すると例外を投げ、直ればやり直せる', () async {
      final viewModel = create();
      repository.error = '書き込めない';

      await expectLater(save(viewModel), throwsException);
      expect(viewModel.isSaving, isFalse);

      repository.error = null;
      await save(viewModel);
      expect(repository.added, hasLength(1));
    });
  });

  test('編集中のサブスクだけを削除できる', () async {
    await create().delete();
    expect(repository.deletedIds, isEmpty);

    await create(original: subscription()).delete();
    expect(repository.deletedIds, ['sub-1']);
  });
}
