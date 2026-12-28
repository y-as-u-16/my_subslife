import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/budget/domain/budget_settings.dart';
import 'package:subslife/features/budget/presentation/budget_settings_view_model.dart';

import '../../../support/fake_rates.dart';
import '../../../support/fake_repositories.dart';
import '../../../support/samples.dart';

void main() {
  late FakeBudgetRepository repository;
  late FakeCurrencyRepository currency;
  late BudgetSettingsViewModel viewModel;
  late int notifications;

  setUp(() {
    repository = FakeBudgetRepository()
      ..settings = const BudgetSettings(
        monthlyBudget: 50000,
        warningThreshold: 0.6,
      );
    notifications = 0;
    currency = FakeCurrencyRepository();
    viewModel = BudgetSettingsViewModel(
      repository: repository,
      currency: currency,
    )..addListener(() => notifications++);
  });

  test('保存済みの予算を出す', () {
    expect(viewModel.monthlyBudget, yen(50000));
  });

  test('保存済みの警告の割合を、開いたときから出す', () {
    expect(viewModel.warningThreshold, 0.6);
  });

  test('桁区切りの金額を読み、金額でない入力や負の値は受け付けない', () {
    expect(viewModel.parseBudget('120,000'), 120000);
    expect(viewModel.parseBudget('0'), 0);
    expect(viewModel.parseBudget(''), isNull);
    expect(viewModel.parseBudget('abc'), isNull);
    expect(viewModel.parseBudget('-1'), isNull);
  });

  test('合計の通貨を変えると、決めた予算は数字のまま、通貨だけが変わる', () async {
    await currency.setTotalCurrency(Currency.usd);

    expect(notifications, 1);
    expect(viewModel.monthlyBudget, dollars(50000));
  });

  test('予算を決めていなければ、通貨に合う目安を出す', () {
    repository.settings = const BudgetSettings();
    expect(viewModel.monthlyBudget, yen(100000));

    currency.totalCurrency = Currency.usd;
    expect(viewModel.monthlyBudget, dollars(600));
  });

  test('編集中に合計の通貨を変えると、入力を捨てて閉じる', () async {
    viewModel.startEditing();

    await currency.setTotalCurrency(Currency.usd);

    expect(viewModel.isEditing, isFalse);
  });

  test('編集中にレートが届いても、編集を続ける', () async {
    viewModel.startEditing();

    currency.receive(yenRate(160));

    expect(viewModel.isEditing, isTrue);
  });

  test('保存すると編集を終える', () async {
    viewModel.startEditing();

    await viewModel.saveBudget(80000);

    expect(viewModel.monthlyBudget, yen(80000));
    expect(viewModel.isEditing, isFalse);
  });

  test('保存に失敗すると編集を続け、直ればやり直せる', () async {
    viewModel.startEditing();
    repository.error = '書き込めない';

    await expectLater(viewModel.saveBudget(80000), throwsException);
    expect(viewModel.monthlyBudget, yen(50000));
    expect(viewModel.isEditing, isTrue);

    repository.error = null;
    await viewModel.saveBudget(80000);
    expect(viewModel.monthlyBudget, yen(80000));
  });

  test('編集をやめても予算は変わらない', () {
    viewModel
      ..startEditing()
      ..cancelEditing();

    expect(viewModel.isEditing, isFalse);
    expect(viewModel.monthlyBudget, yen(50000));
  });

  test('よく使う金額は、選ぶとすぐ保存する', () async {
    await viewModel.applyPreset(100000);

    expect(repository.settings.monthlyBudget, 100000);
  });

  test('スライダーは動かす間は保存せず、離したときに保存する', () async {
    viewModel.previewWarningThreshold(0.9);
    expect(viewModel.warningThreshold, 0.9);
    expect(repository.settings.warningThreshold, 0.6);

    await viewModel.saveWarningThreshold(0.9);
    expect(repository.settings.warningThreshold, 0.9);
  });

  test('開いたあとに設定を読み終えたら、読めた割合を出す', () async {
    await repository.setWarningThreshold(0.9);

    expect(viewModel.warningThreshold, 0.9);
  });

  test('割合を保存できなければ、保存済みの位置に戻る', () async {
    repository.error = '書き込めない';
    viewModel.previewWarningThreshold(0.9);

    await expectLater(viewModel.saveWarningThreshold(0.9), throwsException);

    expect(viewModel.warningThreshold, 0.6);
  });

  test('割合の保存を待つ間に動かし始めたら、その位置を残す', () async {
    viewModel.previewWarningThreshold(0.9);
    final saving = viewModel.saveWarningThreshold(0.9);
    viewModel.previewWarningThreshold(0.7);
    await saving;

    expect(viewModel.warningThreshold, 0.7);
  });

  test('保存した設定が変わったら画面へ伝える', () async {
    await repository.setMonthlyBudget(70000);

    expect(notifications, 1);
    expect(viewModel.monthlyBudget, yen(70000));
  });
}
