import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/budget/domain/budget_settings.dart';
import 'package:subslife/features/budget/presentation/budget_settings_view_model.dart';

import '../../../support/fake_repositories.dart';

void main() {
  late FakeBudgetRepository repository;
  late BudgetSettingsViewModel viewModel;
  late int notifications;

  setUp(() {
    repository = FakeBudgetRepository()
      ..settings = const BudgetSettings(
        monthlyBudget: 50000,
        isNotificationEnabled: false,
        warningThreshold: 0.6,
      );
    notifications = 0;
    viewModel = BudgetSettingsViewModel(repository: repository)
      ..addListener(() => notifications++);
  });

  test('保存済みの予算と通知の設定を出す', () {
    expect(viewModel.monthlyBudget, 50000);
    expect(viewModel.isNotificationEnabled, isFalse);
  });

  test('保存済みの警告の割合は、描き直さずに取り込む', () {
    expect(viewModel.warningThreshold, 0.8);

    viewModel.restoreWarningThreshold();

    expect(viewModel.warningThreshold, 0.6);
    expect(notifications, 0);
  });

  test('桁区切りの金額を読み、金額でない入力や負の値は受け付けない', () {
    expect(viewModel.parseBudget('120,000'), 120000);
    expect(viewModel.parseBudget('0'), 0);
    expect(viewModel.parseBudget(''), isNull);
    expect(viewModel.parseBudget('abc'), isNull);
    expect(viewModel.parseBudget('-1'), isNull);
  });

  test('保存すると編集を終える', () async {
    viewModel.startEditing();

    await viewModel.saveBudget(80000);

    expect(viewModel.monthlyBudget, 80000);
    expect(viewModel.isEditing, isFalse);
  });

  test('保存に失敗すると編集を続け、直ればやり直せる', () async {
    viewModel.startEditing();
    repository.error = '書き込めない';

    await expectLater(viewModel.saveBudget(80000), throwsException);
    expect(viewModel.monthlyBudget, 50000);
    expect(viewModel.isEditing, isTrue);

    repository.error = null;
    await viewModel.saveBudget(80000);
    expect(viewModel.monthlyBudget, 80000);
  });

  test('編集をやめても予算は変わらない', () {
    viewModel
      ..startEditing()
      ..cancelEditing();

    expect(viewModel.isEditing, isFalse);
    expect(viewModel.monthlyBudget, 50000);
  });

  test('よく使う金額と通知は、選ぶとすぐ保存する', () async {
    await viewModel.applyPreset(100000);
    await viewModel.setNotificationEnabled(true);

    expect(repository.settings.monthlyBudget, 100000);
    expect(repository.settings.isNotificationEnabled, isTrue);
  });

  test('スライダーは動かす間は保存せず、離したときに保存する', () async {
    viewModel.previewWarningThreshold(0.9);
    expect(viewModel.warningThreshold, 0.9);
    expect(repository.settings.warningThreshold, 0.6);

    await viewModel.saveWarningThreshold(0.9);
    expect(repository.settings.warningThreshold, 0.9);
  });

  test('保存した設定が変わったら画面へ伝える', () async {
    await repository.setNotificationEnabled(isEnabled: true);

    expect(notifications, 1);
    expect(viewModel.isNotificationEnabled, isTrue);
  });
}
