import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_form_view_model.dart';
import 'package:subslife/features/expense/presentation/expense_labels.dart';

import '../../../support/localized_app.dart';

/// 取り違えはコンパイルでは見つからず、別のカテゴリの名前が出てしまう。
void main() {
  final ja = lookupAppLocalizations(japanese);
  final en = lookupAppLocalizations(english);

  test('カテゴリの名前', () {
    expect(
      {
        for (final it in ExpenseCategory.values)
          it: (it.label(ja), it.label(en)),
      },
      {
        ExpenseCategory.food: ('食費', 'Food'),
        ExpenseCategory.transport: ('交通費', 'Transport'),
        ExpenseCategory.entertainment: ('エンタメ', 'Entertainment'),
        ExpenseCategory.shopping: ('買い物', 'Shopping'),
        ExpenseCategory.utility: ('光熱費', 'Utilities'),
        ExpenseCategory.medical: ('医療費', 'Medical'),
        ExpenseCategory.education: ('教育費', 'Education'),
        ExpenseCategory.subscription: ('サブスク', 'Subscription'),
        ExpenseCategory.other: ('その他', 'Other'),
      },
    );
  });

  test('入力エラー', () {
    expect(
      {
        for (final it in ExpenseInputError.values)
          it: (it.label(ja, Currency.jpy), it.label(en, Currency.usd)),
      },
      {
        ExpenseInputError.amountEmpty: ('金額を入力してください', 'Enter an amount'),
        ExpenseInputError.amountInvalid: (
          '正しい金額を入力してください',
          'Enter a valid amount',
        ),
        ExpenseInputError.amountTooManyDecimals: (
          '小数点以下は入力できません',
          'Use up to 2 decimal places',
        ),
        ExpenseInputError.amountTooLarge: (
          '金額は10,000,000円以下で入力してください',
          r'Enter $100,000 or less',
        ),
        ExpenseInputError.descriptionEmpty: (
          '説明を入力してください',
          'Enter a description',
        ),
        ExpenseInputError.descriptionTooLong: (
          '説明は100文字以内で入力してください',
          'Use 100 characters or fewer',
        ),
      },
    );
  });
}
