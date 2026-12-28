import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_view_model.dart';

extension SubscriptionCategoryLabel on SubscriptionCategory {
  String label(AppLocalizations l10n) => switch (this) {
    SubscriptionCategory.entertainment =>
      l10n.subscriptionCategoryEntertainment,
    SubscriptionCategory.work => l10n.subscriptionCategoryWork,
    SubscriptionCategory.lifestyle => l10n.subscriptionCategoryLifestyle,
    SubscriptionCategory.education => l10n.subscriptionCategoryEducation,
    SubscriptionCategory.health => l10n.subscriptionCategoryHealth,
    SubscriptionCategory.other => l10n.subscriptionCategoryOther,
  };
}

extension SubscriptionStatusLabel on SubscriptionStatus {
  String label(AppLocalizations l10n) => switch (this) {
    SubscriptionStatus.active => l10n.subscriptionStatusActive,
    SubscriptionStatus.cancelled => l10n.subscriptionStatusCancelled,
    SubscriptionStatus.trial => l10n.subscriptionStatusTrial,
  };
}

extension BillingCycleLabel on BillingCycle {
  String label(AppLocalizations l10n) => switch (this) {
    BillingCycle.monthly => l10n.subscriptionCycleMonthly,
    BillingCycle.yearly => l10n.subscriptionCycleYearly,
    BillingCycle.custom => l10n.subscriptionCycleCustom,
  };

  /// 金額の後ろに添える単位。
  String priceUnit(AppLocalizations l10n) => switch (this) {
    BillingCycle.monthly => l10n.subscriptionPriceUnitMonthly,
    BillingCycle.yearly => l10n.subscriptionPriceUnitYearly,
    BillingCycle.custom => l10n.subscriptionPriceUnitCustom,
  };
}

extension SubscriptionInputErrorLabel on SubscriptionInputError {
  /// [currency] は、フォームで選んでいる通貨。
  String label(AppLocalizations l10n, Currency currency) => switch (this) {
    SubscriptionInputError.nameEmpty => l10n.subscriptionErrorNameEmpty,
    SubscriptionInputError.nameTooLong => l10n.subscriptionErrorNameTooLong,
    SubscriptionInputError.priceEmpty => l10n.subscriptionErrorPriceEmpty,
    SubscriptionInputError.priceInvalid => l10n.subscriptionErrorPriceInvalid,
    SubscriptionInputError.priceTooManyDecimals => l10n.amountErrorDecimals(
      currency.decimalDigits,
    ),
    SubscriptionInputError.priceTooLarge => l10n.subscriptionErrorPriceTooLarge(
      l10n.wholeAmountLabel(
        SubscriptionFormViewModel.maxPriceOf(currency),
        currency,
      ),
    ),
    SubscriptionInputError.daysEmpty => l10n.subscriptionErrorDaysEmpty,
    SubscriptionInputError.daysTooSmall => l10n.subscriptionErrorDaysTooSmall,
    SubscriptionInputError.daysTooLarge => l10n.subscriptionErrorDaysTooLarge,
  };
}
