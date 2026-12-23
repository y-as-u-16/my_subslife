import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/features/budget/data/budget_repository_impl.dart';

import '../../../support/failing_preferences.dart';

void main() {
  late BudgetRepositoryImpl repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = BudgetRepositoryImpl();
  });

  test('組み替え前の版が保存した設定を読める', () async {
    SharedPreferences.setMockInitialValues({
      'monthly_budget': 50000.0,
      'budget_notification_enabled': false,
      'budget_warning_threshold': 0.6,
    });
    final loadingStates = <bool>[];
    repository.changes.listen((_) => loadingStates.add(repository.isLoading));

    await repository.load();

    expect(repository.settings.monthlyBudget, 50000);
    expect(repository.settings.isNotificationEnabled, isFalse);
    expect(repository.settings.warningThreshold, 0.6);
    expect(loadingStates, [true, false]);
  });

  test('保存した設定が無ければ、既定値になる', () async {
    await repository.load();

    expect(repository.settings.monthlyBudget, 100000);
    expect(repository.settings.isNotificationEnabled, isTrue);
    expect(repository.settings.warningThreshold, 0.8);
  });

  test('変えた設定は、組み替え前の版と同じキーで残る', () async {
    await repository.setMonthlyBudget(0);
    await repository.setNotificationEnabled(isEnabled: false);
    await repository.setWarningThreshold(1);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble('monthly_budget'), 0);
    expect(prefs.getBool('budget_notification_enabled'), isFalse);
    expect(prefs.getDouble('budget_warning_threshold'), 1);
    expect(repository.settings.monthlyBudget, 0);
  });

  test('続けて変えても、先に変えた設定が消えない', () async {
    await Future.wait([
      repository.setMonthlyBudget(50000),
      repository.setNotificationEnabled(isEnabled: false),
      repository.setWarningThreshold(0.5),
    ]);

    expect(repository.settings.monthlyBudget, 50000);
    expect(repository.settings.isNotificationEnabled, isFalse);
    expect(repository.settings.warningThreshold, 0.5);
  });

  test('範囲外の値は受け付けず、今の設定を変えない', () async {
    await expectLater(repository.setMonthlyBudget(-1), throwsArgumentError);
    await expectLater(repository.setWarningThreshold(1.1), throwsArgumentError);
    await expectLater(
      repository.setWarningThreshold(-0.1),
      throwsArgumentError,
    );
    expect(repository.settings.monthlyBudget, 100000);
    expect(repository.settings.warningThreshold, 0.8);
  });

  test('読み込みに失敗しても、既定値のまま使い続けられる', () async {
    FailingPreferences.install();

    await repository.load();

    expect(repository.isLoading, isFalse);
    expect(repository.settings.monthlyBudget, 100000);
  });

  test('保存に失敗すると設定は変わらず、直ったあとはやり直せる', () async {
    final store = FailingPreferences.install()..isFailing = false;
    await repository.load();
    store.isFailing = true;

    await expectLater(
      repository.setMonthlyBudget(1),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          '文言',
          'Exception: 予算の設定に失敗しました',
        ),
      ),
    );
    await expectLater(
      repository.setNotificationEnabled(isEnabled: false),
      throwsException,
    );
    await expectLater(repository.setWarningThreshold(0.5), throwsException);
    expect(repository.settings.monthlyBudget, 100000);
    expect(repository.settings.isNotificationEnabled, isTrue);
    expect(repository.settings.warningThreshold, 0.8);

    store.isFailing = false;
    await repository.setMonthlyBudget(1);
    expect(repository.settings.monthlyBudget, 1);
  });

  test('端末が保存を断ったときも、失敗として扱う', () async {
    final store = FailingPreferences.install()
      ..isFailing = false
      ..isRejecting = true;
    await repository.load();

    await expectLater(repository.setMonthlyBudget(1), throwsException);
    expect(repository.settings.monthlyBudget, 100000);

    store.isRejecting = false;
    await repository.setMonthlyBudget(1);
    expect(repository.settings.monthlyBudget, 1);
  });

  test('保存できなかった値は、読み直しても出てこない', () async {
    final store = FailingPreferences.install()..isFailing = false;
    await repository.load();
    store.isFailing = true;
    await expectLater(repository.setMonthlyBudget(1), throwsException);
    store.isFailing = false;

    await repository.load();

    expect(repository.settings.monthlyBudget, 100000);
  });
}
