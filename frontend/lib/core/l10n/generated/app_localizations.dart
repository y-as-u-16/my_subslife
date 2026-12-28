import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
  ];

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// 下のタブ。5 つ並ぶので短くする
  ///
  /// In en, this message translates to:
  /// **'Subs'**
  String get tabSubscription;

  /// No description provided for @tabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get tabCalendar;

  /// No description provided for @tabExpense.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get tabExpense;

  /// No description provided for @tabAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get tabAnalytics;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get commonUpdate;

  /// No description provided for @commonSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get commonSaving;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// No description provided for @commonErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonErrorTitle;

  /// No description provided for @commonLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your records'**
  String get commonLoadFailed;

  /// No description provided for @commonDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get commonDeleteTitle;

  /// No description provided for @commonPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get commonPreviousMonth;

  /// No description provided for @commonNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get commonNextMonth;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get commonCategory;

  /// サブスクの引き落とし。カレンダーの印の説明と、予定の種類に出す
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get commonBilling;

  /// No description provided for @commonExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get commonExpense;

  /// No description provided for @commonCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String commonCount(int count);

  /// 一覧の補足に、カテゴリと日付などを並べる形
  ///
  /// In en, this message translates to:
  /// **'{first} · {second}'**
  String commonDotJoined(String first, String second);

  /// グラフの読み上げで、月ごとの金額を区切る
  ///
  /// In en, this message translates to:
  /// **', '**
  String get commonListSeparator;

  /// 引き落とし日の丸の読み上げ
  ///
  /// In en, this message translates to:
  /// **'Billing day {day}'**
  String commonBillingDay(int day);

  /// amount は桁を区切ったあとの数字。数字の後ろの部分は小さく出す
  ///
  /// In en, this message translates to:
  /// **'¥{amount}'**
  String amountYen(String amount);

  /// 金額の入力欄の右端に出す単位
  ///
  /// In en, this message translates to:
  /// **'yen'**
  String get amountYenUnit;

  /// No description provided for @amountUsd.
  ///
  /// In en, this message translates to:
  /// **'\${amount}'**
  String amountUsd(String amount);

  /// No description provided for @amountUsdUnit.
  ///
  /// In en, this message translates to:
  /// **'dollars'**
  String get amountUsdUnit;

  /// 参考のレートで換算した金額。amount は通貨の印まで付いた金額
  ///
  /// In en, this message translates to:
  /// **'≈ {amount}'**
  String amountApproximate(String amount);

  /// No description provided for @amountErrorDecimals.
  ///
  /// In en, this message translates to:
  /// **'{digits, plural, =0{Enter a whole number} other{Use up to {digits} decimal places}}'**
  String amountErrorDecimals(int digits);

  /// No description provided for @currencyYen.
  ///
  /// In en, this message translates to:
  /// **'Yen (¥)'**
  String get currencyYen;

  /// No description provided for @currencyUsd.
  ///
  /// In en, this message translates to:
  /// **'US dollar (\$)'**
  String get currencyUsd;

  /// No description provided for @currencyRate.
  ///
  /// In en, this message translates to:
  /// **'Converted at \$1 = {rate} (reference rate, {date})'**
  String currencyRate(String rate, String date);

  /// No description provided for @currencyRateSource.
  ///
  /// In en, this message translates to:
  /// **'{rate}\nRates by Frankfurter'**
  String currencyRateSource(String rate);

  /// No description provided for @currencyMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item isn\'t} other{{count} items aren\'t}} in the total because the exchange rate isn\'t available yet'**
  String currencyMissing(int count);

  /// No description provided for @currencyTotalTitle.
  ///
  /// In en, this message translates to:
  /// **'Currency for totals'**
  String get currencyTotalTitle;

  /// No description provided for @currencyTotalNote.
  ///
  /// In en, this message translates to:
  /// **'Used for totals, your budget, and expenses. Each subscription has its own currency.'**
  String get currencyTotalNote;

  /// No description provided for @currencyChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change totals to {currency}?'**
  String currencyChangeTitle(String currency);

  /// No description provided for @currencyChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Expenses and the budget you\'ve entered won\'t be converted. The numbers stay the same and only the currency changes, so an expense of {before} becomes {after}.\nSubscriptions keep their own currency. Only their totals are converted.'**
  String currencyChangeNote(String before, String after);

  /// No description provided for @currencyChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get currencyChange;

  /// No description provided for @currencySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the currency. Please try again.'**
  String get currencySaveFailed;

  /// 右上の + の読み上げ
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get homeAddButton;

  /// No description provided for @homeAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add new'**
  String get homeAddTitle;

  /// No description provided for @homeAddSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get homeAddSubscription;

  /// No description provided for @homeAddSubscriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Anything you pay for monthly, yearly, and so on'**
  String get homeAddSubscriptionHint;

  /// No description provided for @homeAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get homeAddExpense;

  /// No description provided for @homeAddExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'One-off purchases, meals, and so on'**
  String get homeAddExpenseHint;

  /// No description provided for @homeSubscriptionTotal.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions · {count}'**
  String homeSubscriptionTotal(int count);

  /// No description provided for @homeExpenseTotal.
  ///
  /// In en, this message translates to:
  /// **'Expenses · {count}'**
  String homeExpenseTotal(int count);

  /// No description provided for @homeUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming payments'**
  String get homeUpcomingTitle;

  /// No description provided for @homeUpcomingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payments in the next 7 days'**
  String get homeUpcomingEmpty;

  /// No description provided for @homeDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{tomorrow} other{in {days} days}}'**
  String homeDaysLeft(int days);

  /// No description provided for @homeDueToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get homeDueToday;

  /// No description provided for @homeCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses by category'**
  String get homeCategoriesTitle;

  /// No description provided for @homeRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent expenses'**
  String get homeRecentTitle;

  /// No description provided for @homeRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month yet'**
  String get homeRecentEmpty;

  /// No description provided for @homeRecentEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + at the top right to add one'**
  String get homeRecentEmptyHint;

  /// No description provided for @homeBudgetLeft.
  ///
  /// In en, this message translates to:
  /// **'Left in budget'**
  String get homeBudgetLeft;

  /// No description provided for @homeBudgetWarning.
  ///
  /// In en, this message translates to:
  /// **'Running low: left in budget'**
  String get homeBudgetWarning;

  /// No description provided for @homeBudgetExceeded.
  ///
  /// In en, this message translates to:
  /// **'Over budget by'**
  String get homeBudgetExceeded;

  /// No description provided for @homeBudgetUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {budget} used'**
  String homeBudgetUsed(int percent, String budget);

  /// No description provided for @subscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subscriptionTitle;

  /// No description provided for @subscriptionAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add subscription'**
  String get subscriptionAddButton;

  /// No description provided for @subscriptionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get subscriptionSearch;

  /// No description provided for @subscriptionSearchClose.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get subscriptionSearchClose;

  /// No description provided for @subscriptionSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or category'**
  String get subscriptionSearchHint;

  /// No description provided for @subscriptionSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear text'**
  String get subscriptionSearchClear;

  /// No description provided for @subscriptionSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get subscriptionSearchEmpty;

  /// No description provided for @subscriptionSearchEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Try a different keyword'**
  String get subscriptionSearchEmptyHint;

  /// No description provided for @subscriptionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions'**
  String get subscriptionEmpty;

  /// No description provided for @subscriptionEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + at the top right to add one'**
  String get subscriptionEmptyHint;

  /// No description provided for @subscriptionPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Per month'**
  String get subscriptionPerMonth;

  /// No description provided for @subscriptionPerYear.
  ///
  /// In en, this message translates to:
  /// **'{amount} per year'**
  String subscriptionPerYear(String amount);

  /// No description provided for @subscriptionStatusCount.
  ///
  /// In en, this message translates to:
  /// **'{status} {count}'**
  String subscriptionStatusCount(String status, int count);

  /// No description provided for @subscriptionNextDate.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String subscriptionNextDate(DateTime date);

  /// 金額のすぐ後ろに小さく出す
  ///
  /// In en, this message translates to:
  /// **'/ mo'**
  String get subscriptionPriceUnitMonthly;

  /// No description provided for @subscriptionPriceUnitYearly.
  ///
  /// In en, this message translates to:
  /// **'/ yr'**
  String get subscriptionPriceUnitYearly;

  /// No description provided for @subscriptionPriceUnitCustom.
  ///
  /// In en, this message translates to:
  /// **'/ cycle'**
  String get subscriptionPriceUnitCustom;

  /// No description provided for @subscriptionFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add subscription'**
  String get subscriptionFormAddTitle;

  /// No description provided for @subscriptionFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit subscription'**
  String get subscriptionFormEditTitle;

  /// No description provided for @subscriptionFormName.
  ///
  /// In en, this message translates to:
  /// **'Service name'**
  String get subscriptionFormName;

  /// No description provided for @subscriptionFormNameHint.
  ///
  /// In en, this message translates to:
  /// **'Netflix, Spotify, etc.'**
  String get subscriptionFormNameHint;

  /// No description provided for @subscriptionFormPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get subscriptionFormPrice;

  /// No description provided for @subscriptionFormCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get subscriptionFormCurrency;

  /// No description provided for @subscriptionFormCycle.
  ///
  /// In en, this message translates to:
  /// **'Billing cycle'**
  String get subscriptionFormCycle;

  /// No description provided for @subscriptionFormCustomDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Number of days (e.g. 14)'**
  String get subscriptionFormCustomDaysHint;

  /// No description provided for @subscriptionFormCustomDaysUnit.
  ///
  /// In en, this message translates to:
  /// **'day(s)'**
  String get subscriptionFormCustomDaysUnit;

  /// No description provided for @subscriptionFormStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get subscriptionFormStartDate;

  /// No description provided for @subscriptionFormStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get subscriptionFormStatus;

  /// No description provided for @subscriptionFormMemo.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get subscriptionFormMemo;

  /// No description provided for @subscriptionFormMemoHint.
  ///
  /// In en, this message translates to:
  /// **'Anything you want to remember'**
  String get subscriptionFormMemoHint;

  /// No description provided for @subscriptionAdded.
  ///
  /// In en, this message translates to:
  /// **'Subscription added'**
  String get subscriptionAdded;

  /// No description provided for @subscriptionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Subscription updated'**
  String get subscriptionUpdated;

  /// No description provided for @subscriptionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Subscription deleted'**
  String get subscriptionDeleted;

  /// No description provided for @subscriptionSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the subscription. Please try again.'**
  String get subscriptionSaveFailed;

  /// No description provided for @subscriptionDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the subscription. Please try again.'**
  String get subscriptionDeleteFailed;

  /// No description provided for @subscriptionDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?\nThis can\'t be undone.'**
  String subscriptionDeleteConfirm(String name);

  /// No description provided for @subscriptionErrorNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a service name'**
  String get subscriptionErrorNameEmpty;

  /// No description provided for @subscriptionErrorNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use 50 characters or fewer'**
  String get subscriptionErrorNameTooLong;

  /// No description provided for @subscriptionErrorPriceEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a price'**
  String get subscriptionErrorPriceEmpty;

  /// No description provided for @subscriptionErrorPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price'**
  String get subscriptionErrorPriceInvalid;

  /// No description provided for @subscriptionErrorPriceTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Enter {limit} or less'**
  String subscriptionErrorPriceTooLarge(String limit);

  /// No description provided for @subscriptionErrorDaysEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of days'**
  String get subscriptionErrorDaysEmpty;

  /// No description provided for @subscriptionErrorDaysTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 day or more'**
  String get subscriptionErrorDaysTooSmall;

  /// No description provided for @subscriptionErrorDaysTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Enter 365 days or fewer'**
  String get subscriptionErrorDaysTooLarge;

  /// No description provided for @subscriptionCycleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get subscriptionCycleMonthly;

  /// No description provided for @subscriptionCycleYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get subscriptionCycleYearly;

  /// No description provided for @subscriptionCycleCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get subscriptionCycleCustom;

  /// No description provided for @subscriptionStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subscriptionStatusActive;

  /// No description provided for @subscriptionStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get subscriptionStatusCancelled;

  /// No description provided for @subscriptionStatusTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get subscriptionStatusTrial;

  /// 一覧の絞り込みに件数と並べて出す
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get subscriptionStatusTrialShort;

  /// No description provided for @subscriptionCategoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get subscriptionCategoryEntertainment;

  /// No description provided for @subscriptionCategoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get subscriptionCategoryWork;

  /// No description provided for @subscriptionCategoryLifestyle.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle'**
  String get subscriptionCategoryLifestyle;

  /// No description provided for @subscriptionCategoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get subscriptionCategoryEducation;

  /// No description provided for @subscriptionCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get subscriptionCategoryHealth;

  /// No description provided for @subscriptionCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get subscriptionCategoryOther;

  /// No description provided for @calendarBackToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get calendarBackToToday;

  /// No description provided for @calendarMonthlyTotal.
  ///
  /// In en, this message translates to:
  /// **'{month} payments · {count}'**
  String calendarMonthlyTotal(DateTime month, int count);

  /// 選んだ日の予定の見出し
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String calendarDayTitle(DateTime date);

  /// No description provided for @calendarDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payments on this day'**
  String get calendarDayEmpty;

  /// No description provided for @calendarEventKind.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get calendarEventKind;

  /// No description provided for @calendarEventSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get calendarEventSubscription;

  /// No description provided for @calendarEventExpense.
  ///
  /// In en, this message translates to:
  /// **'Manual expense'**
  String get calendarEventExpense;

  /// No description provided for @calendarEventDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get calendarEventDate;

  /// No description provided for @expenseAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseAddButton;

  /// No description provided for @expensePickMonth.
  ///
  /// In en, this message translates to:
  /// **'Choose a month'**
  String get expensePickMonth;

  /// No description provided for @expenseListTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenseListTitle;

  /// No description provided for @expenseListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses'**
  String get expenseListEmpty;

  /// No description provided for @expenseListEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + at the top right to add one'**
  String get expenseListEmptyHint;

  /// No description provided for @expenseTotal.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get expenseTotal;

  /// No description provided for @expenseBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Manual: {manual} · Subscriptions: {subscription}'**
  String expenseBreakdown(int manual, int subscription);

  /// No description provided for @expenseFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseFormAddTitle;

  /// No description provided for @expenseFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expenseFormEditTitle;

  /// No description provided for @expenseFormAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get expenseFormAmount;

  /// No description provided for @expenseFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get expenseFormDescription;

  /// No description provided for @expenseFormDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What did you spend it on?'**
  String get expenseFormDescriptionHint;

  /// No description provided for @expenseFormDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get expenseFormDateTime;

  /// No description provided for @expenseAdded.
  ///
  /// In en, this message translates to:
  /// **'Expense added'**
  String get expenseAdded;

  /// No description provided for @expenseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Expense updated'**
  String get expenseUpdated;

  /// No description provided for @expenseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get expenseDeleted;

  /// No description provided for @expenseSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the expense. Please try again.'**
  String get expenseSaveFailed;

  /// No description provided for @expenseDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the expense. Please try again.'**
  String get expenseDeleteFailed;

  /// No description provided for @expenseDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {description}?'**
  String expenseDeleteConfirm(String description);

  /// No description provided for @expenseErrorAmountEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get expenseErrorAmountEmpty;

  /// No description provided for @expenseErrorAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get expenseErrorAmountInvalid;

  /// No description provided for @expenseErrorAmountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Enter {limit} or less'**
  String expenseErrorAmountTooLarge(String limit);

  /// No description provided for @expenseErrorDescriptionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a description'**
  String get expenseErrorDescriptionEmpty;

  /// No description provided for @expenseErrorDescriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use 100 characters or fewer'**
  String get expenseErrorDescriptionTooLong;

  /// No description provided for @expenseCategoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get expenseCategoryFood;

  /// No description provided for @expenseCategoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get expenseCategoryTransport;

  /// No description provided for @expenseCategoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get expenseCategoryEntertainment;

  /// No description provided for @expenseCategoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get expenseCategoryShopping;

  /// No description provided for @expenseCategoryUtility.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get expenseCategoryUtility;

  /// No description provided for @expenseCategoryMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get expenseCategoryMedical;

  /// No description provided for @expenseCategoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get expenseCategoryEducation;

  /// No description provided for @expenseCategorySubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get expenseCategorySubscription;

  /// No description provided for @expenseCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseCategoryOther;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsTotal.
  ///
  /// In en, this message translates to:
  /// **'This month\'s total'**
  String get analyticsTotal;

  /// No description provided for @analyticsSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get analyticsSubscription;

  /// No description provided for @analyticsExpense.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get analyticsExpense;

  /// No description provided for @analyticsCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get analyticsCategoriesTitle;

  /// No description provided for @analyticsTabExpense.
  ///
  /// In en, this message translates to:
  /// **'This month\'s expenses'**
  String get analyticsTabExpense;

  /// No description provided for @analyticsTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending trend'**
  String get analyticsTrendTitle;

  /// No description provided for @analyticsSubscriptionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions'**
  String get analyticsSubscriptionEmpty;

  /// No description provided for @analyticsExpenseEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month'**
  String get analyticsExpenseEmpty;

  /// No description provided for @budgetMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get budgetMonthly;

  /// No description provided for @budgetChange.
  ///
  /// In en, this message translates to:
  /// **'Change budget'**
  String get budgetChange;

  /// No description provided for @budgetInputHintYen.
  ///
  /// In en, this message translates to:
  /// **'e.g. 100,000'**
  String get budgetInputHintYen;

  /// No description provided for @budgetInputHintUsd.
  ///
  /// In en, this message translates to:
  /// **'e.g. 600'**
  String get budgetInputHintUsd;

  /// No description provided for @budgetInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get budgetInvalid;

  /// No description provided for @budgetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Budget updated'**
  String get budgetUpdated;

  /// No description provided for @budgetSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your budget settings. Please try again.'**
  String get budgetSaveFailed;

  /// No description provided for @budgetPresetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Common amounts'**
  String get budgetPresetsTitle;

  /// No description provided for @budgetPresetSaving.
  ///
  /// In en, this message translates to:
  /// **'Thrifty'**
  String get budgetPresetSaving;

  /// No description provided for @budgetPresetBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get budgetPresetBalanced;

  /// No description provided for @budgetPresetRelaxed.
  ///
  /// In en, this message translates to:
  /// **'Comfortable'**
  String get budgetPresetRelaxed;

  /// No description provided for @budgetPresetPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get budgetPresetPremium;

  /// No description provided for @budgetWarningSection.
  ///
  /// In en, this message translates to:
  /// **'Budget alerts'**
  String get budgetWarningSection;

  /// No description provided for @budgetWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'When to warn'**
  String get budgetWarningTitle;

  /// No description provided for @budgetWarningAt.
  ///
  /// In en, this message translates to:
  /// **'Warn at {percent}% of budget'**
  String budgetWarningAt(int percent);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Use device language'**
  String get settingsLanguageSystem;

  /// 読めない言語の画面からでも選べるよう、どの言語でもこの表記にする
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get settingsLanguageJapanese;

  /// settingsLanguageJapanese と同じ理由で、どの言語でもこの表記にする
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the language. Please try again.'**
  String get settingsLanguageSaveFailed;

  /// No description provided for @settingsAdPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ads'**
  String get settingsAdPrivacyTitle;

  /// No description provided for @settingsAdPrivacyOpen.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy settings'**
  String get settingsAdPrivacyOpen;

  /// No description provided for @settingsAdPrivacyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the settings. Check your connection and try again.'**
  String get settingsAdPrivacyFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
