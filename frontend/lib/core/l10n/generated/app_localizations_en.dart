// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabHome => 'Home';

  @override
  String get tabSubscription => 'Subs';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get tabExpense => 'Expenses';

  @override
  String get tabAnalytics => 'Analytics';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonSave => 'Save';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonUpdate => 'Update';

  @override
  String get commonSaving => 'Saving';

  @override
  String get commonLoading => 'Loading';

  @override
  String get commonErrorTitle => 'Something went wrong';

  @override
  String get commonLoadFailed => 'Couldn\'t load your records';

  @override
  String get commonDeleteTitle => 'Confirm deletion';

  @override
  String get commonPreviousMonth => 'Previous month';

  @override
  String get commonNextMonth => 'Next month';

  @override
  String get commonToday => 'Today';

  @override
  String get commonCategory => 'Category';

  @override
  String get commonBilling => 'Subscription';

  @override
  String get commonExpense => 'Expense';

  @override
  String commonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String commonDotJoined(String first, String second) {
    return '$first · $second';
  }

  @override
  String get commonListSeparator => ', ';

  @override
  String commonBillingDay(int day) {
    return 'Billing day $day';
  }

  @override
  String amountYen(String amount) {
    return '¥$amount';
  }

  @override
  String get amountYenUnit => 'yen';

  @override
  String amountUsd(String amount) {
    return '\$$amount';
  }

  @override
  String get amountUsdUnit => 'dollars';

  @override
  String amountApproximate(String amount) {
    return '≈ $amount';
  }

  @override
  String amountErrorDecimals(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Use up to $digits decimal places',
      zero: 'Enter a whole number',
    );
    return '$_temp0';
  }

  @override
  String get currencyYen => 'Yen (¥)';

  @override
  String get currencyUsd => 'US dollar (\$)';

  @override
  String currencyRate(String rate, String date) {
    return 'Converted at \$1 = $rate (reference rate, $date)';
  }

  @override
  String currencyRateSource(String rate) {
    return '$rate\nRates by Frankfurter';
  }

  @override
  String currencyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items aren\'t',
      one: '1 item isn\'t',
    );
    return '$_temp0 in the total because the exchange rate isn\'t available yet';
  }

  @override
  String get currencyTotalTitle => 'Currency for totals';

  @override
  String get currencyTotalNote =>
      'Used for totals, your budget, and expenses. Each subscription has its own currency.';

  @override
  String currencyChangeTitle(String currency) {
    return 'Change totals to $currency?';
  }

  @override
  String currencyChangeNote(String before, String after) {
    return 'Expenses and the budget you\'ve entered won\'t be converted. The numbers stay the same and only the currency changes, so an expense of $before becomes $after.\nSubscriptions keep their own currency. Only their totals are converted.';
  }

  @override
  String get currencyChange => 'Change';

  @override
  String get currencySaveFailed =>
      'Couldn\'t change the currency. Please try again.';

  @override
  String get homeAddButton => 'Add';

  @override
  String get homeAddTitle => 'Add new';

  @override
  String get homeAddSubscription => 'Subscription';

  @override
  String get homeAddSubscriptionHint =>
      'Anything you pay for monthly, yearly, and so on';

  @override
  String get homeAddExpense => 'Expense';

  @override
  String get homeAddExpenseHint => 'One-off purchases, meals, and so on';

  @override
  String homeSubscriptionTotal(int count) {
    return 'Subscriptions · $count';
  }

  @override
  String homeExpenseTotal(int count) {
    return 'Expenses · $count';
  }

  @override
  String get homeUpcomingTitle => 'Upcoming payments';

  @override
  String get homeUpcomingEmpty => 'No payments in the next 7 days';

  @override
  String homeDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get homeDueToday => 'today';

  @override
  String get homeCategoriesTitle => 'Expenses by category';

  @override
  String get homeRecentTitle => 'Recent expenses';

  @override
  String get homeRecentEmpty => 'No expenses this month yet';

  @override
  String get homeRecentEmptyHint => 'Tap + at the top right to add one';

  @override
  String get homeBudgetLeft => 'Left in budget';

  @override
  String get homeBudgetWarning => 'Running low: left in budget';

  @override
  String get homeBudgetExceeded => 'Over budget by';

  @override
  String homeBudgetUsed(int percent, String budget) {
    return '$percent% of $budget used';
  }

  @override
  String get subscriptionTitle => 'Subscriptions';

  @override
  String get subscriptionAddButton => 'Add subscription';

  @override
  String get subscriptionSearch => 'Search';

  @override
  String get subscriptionSearchClose => 'Close search';

  @override
  String get subscriptionSearchHint => 'Search by name or category';

  @override
  String get subscriptionSearchClear => 'Clear text';

  @override
  String get subscriptionSearchEmpty => 'No results found';

  @override
  String get subscriptionSearchEmptyHint => 'Try a different keyword';

  @override
  String get subscriptionEmpty => 'No subscriptions';

  @override
  String get subscriptionEmptyHint => 'Tap + at the top right to add one';

  @override
  String get subscriptionPerMonth => 'Per month';

  @override
  String subscriptionPerYear(String amount) {
    return '$amount per year';
  }

  @override
  String subscriptionStatusCount(String status, int count) {
    return '$status $count';
  }

  @override
  String subscriptionNextDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Next: $dateString';
  }

  @override
  String get subscriptionPriceUnitMonthly => '/ mo';

  @override
  String get subscriptionPriceUnitYearly => '/ yr';

  @override
  String get subscriptionPriceUnitCustom => '/ cycle';

  @override
  String get subscriptionFormAddTitle => 'Add subscription';

  @override
  String get subscriptionFormEditTitle => 'Edit subscription';

  @override
  String get subscriptionFormName => 'Service name';

  @override
  String get subscriptionFormNameHint => 'Netflix, Spotify, etc.';

  @override
  String get subscriptionFormPrice => 'Price';

  @override
  String get subscriptionFormCurrency => 'Currency';

  @override
  String get subscriptionFormCycle => 'Billing cycle';

  @override
  String get subscriptionFormCustomDaysHint => 'Number of days (e.g. 14)';

  @override
  String get subscriptionFormCustomDaysUnit => 'day(s)';

  @override
  String get subscriptionFormStartDate => 'Start date';

  @override
  String get subscriptionFormStatus => 'Status';

  @override
  String get subscriptionFormMemo => 'Notes (optional)';

  @override
  String get subscriptionFormMemoHint => 'Anything you want to remember';

  @override
  String get subscriptionAdded => 'Subscription added';

  @override
  String get subscriptionUpdated => 'Subscription updated';

  @override
  String get subscriptionDeleted => 'Subscription deleted';

  @override
  String get subscriptionSaveFailed =>
      'Couldn\'t save the subscription. Please try again.';

  @override
  String get subscriptionDeleteFailed =>
      'Couldn\'t delete the subscription. Please try again.';

  @override
  String subscriptionDeleteConfirm(String name) {
    return 'Delete $name?\nThis can\'t be undone.';
  }

  @override
  String get subscriptionErrorNameEmpty => 'Enter a service name';

  @override
  String get subscriptionErrorNameTooLong => 'Use 50 characters or fewer';

  @override
  String get subscriptionErrorPriceEmpty => 'Enter a price';

  @override
  String get subscriptionErrorPriceInvalid => 'Enter a valid price';

  @override
  String subscriptionErrorPriceTooLarge(String limit) {
    return 'Enter $limit or less';
  }

  @override
  String get subscriptionErrorDaysEmpty => 'Enter the number of days';

  @override
  String get subscriptionErrorDaysTooSmall => 'Enter 1 day or more';

  @override
  String get subscriptionErrorDaysTooLarge => 'Enter 365 days or fewer';

  @override
  String get subscriptionCycleMonthly => 'Monthly';

  @override
  String get subscriptionCycleYearly => 'Yearly';

  @override
  String get subscriptionCycleCustom => 'Custom';

  @override
  String get subscriptionStatusActive => 'Active';

  @override
  String get subscriptionStatusCancelled => 'Canceled';

  @override
  String get subscriptionStatusTrial => 'Free trial';

  @override
  String get subscriptionStatusTrialShort => 'Trial';

  @override
  String get subscriptionCategoryEntertainment => 'Entertainment';

  @override
  String get subscriptionCategoryWork => 'Work';

  @override
  String get subscriptionCategoryLifestyle => 'Lifestyle';

  @override
  String get subscriptionCategoryEducation => 'Education';

  @override
  String get subscriptionCategoryHealth => 'Health';

  @override
  String get subscriptionCategoryOther => 'Other';

  @override
  String get calendarBackToToday => 'Back to today';

  @override
  String calendarMonthlyTotal(DateTime month, int count) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$monthString payments · $count';
  }

  @override
  String calendarDayTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get calendarDayEmpty => 'No payments on this day';

  @override
  String get calendarEventKind => 'Type';

  @override
  String get calendarEventSubscription => 'Subscription';

  @override
  String get calendarEventExpense => 'Manual expense';

  @override
  String get calendarEventDate => 'Date';

  @override
  String get expenseAddButton => 'Add expense';

  @override
  String get expensePickMonth => 'Choose a month';

  @override
  String get expenseListTitle => 'Expenses';

  @override
  String get expenseListEmpty => 'No expenses';

  @override
  String get expenseListEmptyHint => 'Tap + at the top right to add one';

  @override
  String get expenseTotal => 'Total expenses';

  @override
  String expenseBreakdown(int manual, int subscription) {
    return 'Manual: $manual · Subscriptions: $subscription';
  }

  @override
  String get expenseFormAddTitle => 'Add expense';

  @override
  String get expenseFormEditTitle => 'Edit expense';

  @override
  String get expenseFormAmount => 'Amount';

  @override
  String get expenseFormDescription => 'Description';

  @override
  String get expenseFormDescriptionHint => 'What did you spend it on?';

  @override
  String get expenseFormDateTime => 'Date and time';

  @override
  String get expenseAdded => 'Expense added';

  @override
  String get expenseUpdated => 'Expense updated';

  @override
  String get expenseDeleted => 'Expense deleted';

  @override
  String get expenseSaveFailed =>
      'Couldn\'t save the expense. Please try again.';

  @override
  String get expenseDeleteFailed =>
      'Couldn\'t delete the expense. Please try again.';

  @override
  String expenseDeleteConfirm(String description) {
    return 'Delete $description?';
  }

  @override
  String get expenseErrorAmountEmpty => 'Enter an amount';

  @override
  String get expenseErrorAmountInvalid => 'Enter a valid amount';

  @override
  String expenseErrorAmountTooLarge(String limit) {
    return 'Enter $limit or less';
  }

  @override
  String get expenseErrorDescriptionEmpty => 'Enter a description';

  @override
  String get expenseErrorDescriptionTooLong => 'Use 100 characters or fewer';

  @override
  String get expenseCategoryFood => 'Food';

  @override
  String get expenseCategoryTransport => 'Transport';

  @override
  String get expenseCategoryEntertainment => 'Entertainment';

  @override
  String get expenseCategoryShopping => 'Shopping';

  @override
  String get expenseCategoryUtility => 'Utilities';

  @override
  String get expenseCategoryMedical => 'Medical';

  @override
  String get expenseCategoryEducation => 'Education';

  @override
  String get expenseCategorySubscription => 'Subscription';

  @override
  String get expenseCategoryOther => 'Other';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get analyticsTotal => 'This month\'s total';

  @override
  String get analyticsSubscription => 'Subscriptions';

  @override
  String get analyticsExpense => 'Expenses';

  @override
  String get analyticsCategoriesTitle => 'By category';

  @override
  String get analyticsTabExpense => 'This month\'s expenses';

  @override
  String get analyticsTrendTitle => 'Spending trend';

  @override
  String get analyticsSubscriptionEmpty => 'No subscriptions';

  @override
  String get analyticsExpenseEmpty => 'No expenses this month';

  @override
  String get budgetMonthly => 'Monthly budget';

  @override
  String get budgetChange => 'Change budget';

  @override
  String get budgetInputHintYen => 'e.g. 100,000';

  @override
  String get budgetInputHintUsd => 'e.g. 600';

  @override
  String get budgetInvalid => 'Enter a valid amount';

  @override
  String get budgetUpdated => 'Budget updated';

  @override
  String get budgetSaveFailed =>
      'Couldn\'t save your budget settings. Please try again.';

  @override
  String get budgetPresetsTitle => 'Common amounts';

  @override
  String get budgetPresetSaving => 'Thrifty';

  @override
  String get budgetPresetBalanced => 'Balanced';

  @override
  String get budgetPresetRelaxed => 'Comfortable';

  @override
  String get budgetPresetPremium => 'Premium';

  @override
  String get budgetWarningSection => 'Budget alerts';

  @override
  String get budgetWarningTitle => 'When to warn';

  @override
  String budgetWarningAt(int percent) {
    return 'Warn at $percent% of budget';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSystem => 'Use device language';

  @override
  String get settingsLanguageJapanese => '日本語';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageSaveFailed =>
      'Couldn\'t change the language. Please try again.';

  @override
  String get settingsAdPrivacyTitle => 'Ads';

  @override
  String get settingsAdPrivacyOpen => 'Ad privacy settings';

  @override
  String get settingsAdPrivacyFailed =>
      'Couldn\'t open the settings. Check your connection and try again.';
}
