import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/money/currency.dart';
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

  test('予算ちょうどなら、小数の計算の誤差があっても超過にしない', () {
    const settings = BudgetSettings(currency: Currency.usd);
    const spending = 273.00 + 276.91 + 50.09;

    expect(spending, greaterThan(600));
    expect(settings.isExceededBy(spending), isFalse);
    expect(settings.isExceededBy(600.01), isTrue);
  });

  test('予算が 0 なら進捗は 0 で、支出があれば超過になる', () {
    const settings = BudgetSettings(monthlyBudget: 0);

    expect(settings.progressOf(100), 0);
    expect(settings.isWarning(100), isFalse);
    expect(settings.isExceededBy(100), isTrue);
  });
}
