import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/budget/domain/budget_settings.dart';

void main() {
  test('進捗は 0〜1 に収め、警告は閾値以上、超過は予算を超えたとき', () {
    const settings = BudgetSettings();

    expect(settings.progressOf(50000), 0.5);
    expect(settings.progressOf(150000), 1);
    expect(settings.isWarning(79999), isFalse);
    expect(settings.isWarning(80000), isTrue);
    expect(settings.isExceededBy(100000), isFalse);
    expect(settings.isExceededBy(100001), isTrue);
  });

  test('予算が 0 なら進捗は 0 で、支出があれば超過になる', () {
    const settings = BudgetSettings(monthlyBudget: 0);

    expect(settings.progressOf(100), 0);
    expect(settings.isWarning(100), isFalse);
    expect(settings.isExceededBy(100), isTrue);
  });
}
