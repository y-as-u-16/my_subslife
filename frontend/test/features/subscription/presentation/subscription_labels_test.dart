import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_view_model.dart';
import 'package:subslife/features/subscription/presentation/subscription_labels.dart';

import '../../../support/localized_app.dart';

/// 取り違えはコンパイルでは見つからず、別の種類の名前が出てしまう。
void main() {
  final ja = lookupAppLocalizations(japanese);
  final en = lookupAppLocalizations(english);

  test('カテゴリの名前', () {
    expect(
      {
        for (final it in SubscriptionCategory.values)
          it: (it.label(ja), it.label(en)),
      },
      {
        SubscriptionCategory.entertainment: ('エンタメ', 'Entertainment'),
        SubscriptionCategory.work: ('仕事', 'Work'),
        SubscriptionCategory.lifestyle: ('生活', 'Lifestyle'),
        SubscriptionCategory.education: ('教育', 'Education'),
        SubscriptionCategory.health: ('健康', 'Health'),
        SubscriptionCategory.other: ('その他', 'Other'),
      },
    );
  });

  test('契約の状態', () {
    expect(
      {
        for (final it in SubscriptionStatus.values)
          it: (it.label(ja), it.label(en)),
      },
      {
        SubscriptionStatus.active: ('契約中', 'Active'),
        SubscriptionStatus.cancelled: ('解約済み', 'Canceled'),
        SubscriptionStatus.trial: ('無料トライアル中', 'Free trial'),
      },
    );
  });

  test('支払い周期と、金額に添える単位', () {
    expect(
      {
        for (final it in BillingCycle.values)
          it: (it.label(ja), it.label(en), it.priceUnit(ja), it.priceUnit(en)),
      },
      {
        BillingCycle.monthly: ('月額', 'Monthly', '/ 月', '/ mo'),
        BillingCycle.yearly: ('年額', 'Yearly', '/ 年', '/ yr'),
        BillingCycle.custom: ('カスタム', 'Custom', '/ カスタム', '/ cycle'),
      },
    );
  });

  test('入力エラー', () {
    expect(
      {
        for (final it in SubscriptionInputError.values)
          it: (it.label(ja, Currency.jpy), it.label(en, Currency.usd)),
      },
      {
        SubscriptionInputError.nameEmpty: (
          'サービス名を入力してください',
          'Enter a service name',
        ),
        SubscriptionInputError.nameTooLong: (
          'サービス名は50文字以内で入力してください',
          'Use 50 characters or fewer',
        ),
        SubscriptionInputError.priceEmpty: ('料金を入力してください', 'Enter a price'),
        SubscriptionInputError.priceInvalid: (
          '正しい料金を入力してください',
          'Enter a valid price',
        ),
        SubscriptionInputError.priceTooManyDecimals: (
          '小数点以下は入力できません',
          'Use up to 2 decimal places',
        ),
        SubscriptionInputError.priceTooLarge: (
          '料金は1,000,000円以下で入力してください',
          r'Enter $10,000 or less',
        ),
        SubscriptionInputError.daysEmpty: (
          '周期の日数を入力してください',
          'Enter the number of days',
        ),
        SubscriptionInputError.daysTooSmall: (
          '1日以上の日数を入力してください',
          'Enter 1 day or more',
        ),
        SubscriptionInputError.daysTooLarge: (
          '365日以下で入力してください',
          'Enter 365 days or fewer',
        ),
      },
    );
  });
}
