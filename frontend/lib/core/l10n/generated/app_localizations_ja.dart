// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get tabHome => 'ホーム';

  @override
  String get tabSubscription => 'サブスク';

  @override
  String get tabCalendar => 'カレンダー';

  @override
  String get tabExpense => '家計簿';

  @override
  String get tabAnalytics => '分析';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonDelete => '削除';

  @override
  String get commonEdit => '編集';

  @override
  String get commonSave => '保存';

  @override
  String get commonClose => '閉じる';

  @override
  String get commonRetry => '再試行';

  @override
  String get commonAdd => '追加する';

  @override
  String get commonUpdate => '更新する';

  @override
  String get commonSaving => '保存中';

  @override
  String get commonLoading => '読み込み中';

  @override
  String get commonErrorTitle => 'エラーが発生しました';

  @override
  String get commonLoadFailed => '記録を読み込めませんでした';

  @override
  String get commonDeleteTitle => '削除確認';

  @override
  String get commonPreviousMonth => '前の月';

  @override
  String get commonNextMonth => '次の月';

  @override
  String get commonToday => '今日';

  @override
  String get commonCategory => 'カテゴリ';

  @override
  String get commonBilling => '引き落とし';

  @override
  String get commonExpense => '支出';

  @override
  String commonCount(int count) {
    return '$count件';
  }

  @override
  String commonDotJoined(String first, String second) {
    return '$first・$second';
  }

  @override
  String get commonListSeparator => '、';

  @override
  String commonBillingDay(int day) {
    return '$day日';
  }

  @override
  String amountYen(String amount) {
    return '$amount円';
  }

  @override
  String get amountYenUnit => '円';

  @override
  String amountUsd(String amount) {
    return '\$$amount';
  }

  @override
  String get amountUsdUnit => 'ドル';

  @override
  String amountApproximate(String amount) {
    return '約 $amount';
  }

  @override
  String amountErrorDecimals(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: '小数点以下は$digits桁までで入力してください',
      zero: '小数点以下は入力できません',
    );
    return '$_temp0';
  }

  @override
  String get currencyYen => '円（¥）';

  @override
  String get currencyUsd => '米ドル（\$）';

  @override
  String currencyRate(String rate, String date) {
    return '1ドル=$rateで換算（$dateの参考レート）';
  }

  @override
  String currencyRateSource(String rate) {
    return '$rate\nレートの提供: Frankfurter';
  }

  @override
  String currencyMissing(int count) {
    return '為替レートをまだ取得できていないため、$count件が合計に入っていません';
  }

  @override
  String get currencyTotalTitle => '合計の通貨';

  @override
  String get currencyTotalNote => '合計・予算・支出に使います。サブスクの通貨は、1件ごとに選べます。';

  @override
  String currencyChangeTitle(String currency) {
    return '合計の通貨を$currencyに変えますか？';
  }

  @override
  String currencyChangeNote(String before, String after) {
    return '入力済みの支出と予算は換算されません。$beforeの支出は$afterになり、数字はそのままで通貨だけが変わります。\nサブスクは登録した通貨のまま、合計だけを換算します。';
  }

  @override
  String get currencyChange => '変える';

  @override
  String get currencySaveFailed => '通貨を変更できませんでした。もう一度お試しください';

  @override
  String get homeAddButton => '追加';

  @override
  String get homeAddTitle => '新規追加';

  @override
  String get homeAddSubscription => 'サブスク';

  @override
  String get homeAddSubscriptionHint => '毎月・毎年など、くり返し払うもの';

  @override
  String get homeAddExpense => '支出';

  @override
  String get homeAddExpenseHint => '1回だけの買い物や食事など';

  @override
  String homeSubscriptionTotal(int count) {
    return 'サブスク・$count件';
  }

  @override
  String homeExpenseTotal(int count) {
    return '支出・$count件';
  }

  @override
  String get homeUpcomingTitle => 'もうすぐ引き落とし';

  @override
  String get homeUpcomingEmpty => '1週間以内の引き落としはありません';

  @override
  String homeDaysLeft(int days) {
    return 'あと$days日';
  }

  @override
  String get homeDueToday => '今日';

  @override
  String get homeCategoriesTitle => 'カテゴリ別の支出';

  @override
  String get homeRecentTitle => '最近の支出';

  @override
  String get homeRecentEmpty => '今月の支出はまだありません';

  @override
  String get homeRecentEmptyHint => '右上の＋から記録できます';

  @override
  String get homeBudgetLeft => '予算まで あと';

  @override
  String get homeBudgetWarning => '注意・予算まで あと';

  @override
  String get homeBudgetExceeded => '予算を超えた額';

  @override
  String homeBudgetUsed(int percent, String budget) {
    return '$budget中 $percent%';
  }

  @override
  String get subscriptionTitle => 'サブスク';

  @override
  String get subscriptionAddButton => 'サブスクを追加';

  @override
  String get subscriptionSearch => '検索';

  @override
  String get subscriptionSearchClose => '検索をやめる';

  @override
  String get subscriptionSearchHint => '名前やカテゴリで検索';

  @override
  String get subscriptionSearchClear => '入力を消す';

  @override
  String get subscriptionSearchEmpty => '検索結果が見つかりません';

  @override
  String get subscriptionSearchEmptyHint => '別のキーワードで検索してみてください';

  @override
  String get subscriptionEmpty => 'サブスクリプションがありません';

  @override
  String get subscriptionEmptyHint => '右上の＋から追加できます';

  @override
  String get subscriptionPerMonth => '毎月';

  @override
  String subscriptionPerYear(String amount) {
    return '1年で $amount';
  }

  @override
  String subscriptionStatusCount(String status, int count) {
    return '$status $count';
  }

  @override
  String subscriptionNextDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '次は $dateString';
  }

  @override
  String get subscriptionPriceUnitMonthly => '/ 月';

  @override
  String get subscriptionPriceUnitYearly => '/ 年';

  @override
  String get subscriptionPriceUnitCustom => '/ カスタム';

  @override
  String get subscriptionFormAddTitle => 'サブスク追加';

  @override
  String get subscriptionFormEditTitle => 'サブスク編集';

  @override
  String get subscriptionFormName => 'サービス名';

  @override
  String get subscriptionFormNameHint => 'Netflix, Spotify など';

  @override
  String get subscriptionFormPrice => '料金';

  @override
  String get subscriptionFormCurrency => '通貨';

  @override
  String get subscriptionFormCycle => '支払い周期';

  @override
  String get subscriptionFormCustomDaysHint => '周期の日数を入力（例: 14）';

  @override
  String get subscriptionFormCustomDaysUnit => '日ごと';

  @override
  String get subscriptionFormStartDate => '契約開始日';

  @override
  String get subscriptionFormStatus => 'ステータス';

  @override
  String get subscriptionFormMemo => 'メモ（任意）';

  @override
  String get subscriptionFormMemoHint => '特記事項があれば入力してください';

  @override
  String get subscriptionAdded => 'サブスクリプションを追加しました';

  @override
  String get subscriptionUpdated => 'サブスクリプションを更新しました';

  @override
  String get subscriptionDeleted => 'サブスクリプションを削除しました';

  @override
  String get subscriptionSaveFailed => 'サブスクリプションを保存できませんでした。もう一度お試しください';

  @override
  String get subscriptionDeleteFailed => 'サブスクリプションを削除できませんでした。もう一度お試しください';

  @override
  String subscriptionDeleteConfirm(String name) {
    return '$name を削除しますか？\nこの操作は取り消せません。';
  }

  @override
  String get subscriptionErrorNameEmpty => 'サービス名を入力してください';

  @override
  String get subscriptionErrorNameTooLong => 'サービス名は50文字以内で入力してください';

  @override
  String get subscriptionErrorPriceEmpty => '料金を入力してください';

  @override
  String get subscriptionErrorPriceInvalid => '正しい料金を入力してください';

  @override
  String subscriptionErrorPriceTooLarge(String limit) {
    return '料金は$limit以下で入力してください';
  }

  @override
  String get subscriptionErrorDaysEmpty => '周期の日数を入力してください';

  @override
  String get subscriptionErrorDaysTooSmall => '1日以上の日数を入力してください';

  @override
  String get subscriptionErrorDaysTooLarge => '365日以下で入力してください';

  @override
  String get subscriptionCycleMonthly => '月額';

  @override
  String get subscriptionCycleYearly => '年額';

  @override
  String get subscriptionCycleCustom => 'カスタム';

  @override
  String get subscriptionStatusActive => '契約中';

  @override
  String get subscriptionStatusCancelled => '解約済み';

  @override
  String get subscriptionStatusTrial => '無料トライアル中';

  @override
  String get subscriptionStatusTrialShort => 'トライアル';

  @override
  String get subscriptionCategoryEntertainment => 'エンタメ';

  @override
  String get subscriptionCategoryWork => '仕事';

  @override
  String get subscriptionCategoryLifestyle => '生活';

  @override
  String get subscriptionCategoryEducation => '教育';

  @override
  String get subscriptionCategoryHealth => '健康';

  @override
  String get subscriptionCategoryOther => 'その他';

  @override
  String get calendarBackToToday => '今日に戻る';

  @override
  String calendarMonthlyTotal(DateTime month, int count) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$monthStringの支払い・$count件';
  }

  @override
  String calendarDayTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateStringの予定';
  }

  @override
  String get calendarDayEmpty => 'この日の支払いはありません';

  @override
  String get calendarEventKind => '種類';

  @override
  String get calendarEventSubscription => 'サブスクリプション';

  @override
  String get calendarEventExpense => '手入力支出';

  @override
  String get calendarEventDate => '日付';

  @override
  String get expenseAddButton => '支出を追加';

  @override
  String get expensePickMonth => '月を選ぶ';

  @override
  String get expenseListTitle => '支出一覧';

  @override
  String get expenseListEmpty => '支出データがありません';

  @override
  String get expenseListEmptyHint => '右上の＋から記録できます';

  @override
  String get expenseTotal => '支出の合計';

  @override
  String expenseBreakdown(int manual, int subscription) {
    return '手入力 $manual件・サブスク $subscription件';
  }

  @override
  String get expenseFormAddTitle => '支出追加';

  @override
  String get expenseFormEditTitle => '支出編集';

  @override
  String get expenseFormAmount => '金額';

  @override
  String get expenseFormDescription => '説明';

  @override
  String get expenseFormDescriptionHint => '何に使ったかを入力してください';

  @override
  String get expenseFormDateTime => '日時';

  @override
  String get expenseAdded => '支出を追加しました';

  @override
  String get expenseUpdated => '支出を更新しました';

  @override
  String get expenseDeleted => '支出を削除しました';

  @override
  String get expenseSaveFailed => '支出を保存できませんでした。もう一度お試しください';

  @override
  String get expenseDeleteFailed => '支出を削除できませんでした。もう一度お試しください';

  @override
  String expenseDeleteConfirm(String description) {
    return '$description を削除しますか？';
  }

  @override
  String get expenseErrorAmountEmpty => '金額を入力してください';

  @override
  String get expenseErrorAmountInvalid => '正しい金額を入力してください';

  @override
  String expenseErrorAmountTooLarge(String limit) {
    return '金額は$limit以下で入力してください';
  }

  @override
  String get expenseErrorDescriptionEmpty => '説明を入力してください';

  @override
  String get expenseErrorDescriptionTooLong => '説明は100文字以内で入力してください';

  @override
  String get expenseCategoryFood => '食費';

  @override
  String get expenseCategoryTransport => '交通費';

  @override
  String get expenseCategoryEntertainment => 'エンタメ';

  @override
  String get expenseCategoryShopping => '買い物';

  @override
  String get expenseCategoryUtility => '光熱費';

  @override
  String get expenseCategoryMedical => '医療費';

  @override
  String get expenseCategoryEducation => '教育費';

  @override
  String get expenseCategorySubscription => 'サブスク';

  @override
  String get expenseCategoryOther => 'その他';

  @override
  String get analyticsTitle => '分析';

  @override
  String get analyticsTotal => '今月の合計';

  @override
  String get analyticsSubscription => 'サブスク';

  @override
  String get analyticsExpense => '支出';

  @override
  String get analyticsCategoriesTitle => 'カテゴリ別';

  @override
  String get analyticsTabExpense => '今月の支出';

  @override
  String get analyticsTrendTitle => '支出の推移';

  @override
  String get analyticsSubscriptionEmpty => 'サブスクリプションがありません';

  @override
  String get analyticsExpenseEmpty => '今月の支出データがありません';

  @override
  String get budgetMonthly => '毎月の予算';

  @override
  String get budgetChange => '予算を変更';

  @override
  String get budgetInputHintYen => '例: 100,000';

  @override
  String get budgetInputHintUsd => '例: 600';

  @override
  String get budgetInvalid => '有効な金額を入力してください';

  @override
  String get budgetUpdated => '予算を更新しました';

  @override
  String get budgetSaveFailed => '予算の設定を保存できませんでした。もう一度お試しください';

  @override
  String get budgetPresetsTitle => 'よく使う金額';

  @override
  String get budgetPresetSaving => '節約志向';

  @override
  String get budgetPresetBalanced => 'バランス型';

  @override
  String get budgetPresetRelaxed => '余裕あり';

  @override
  String get budgetPresetPremium => 'プレミアム';

  @override
  String get budgetWarningSection => '警告';

  @override
  String get budgetWarningTitle => '警告タイミング';

  @override
  String budgetWarningAt(int percent) {
    return '予算の$percent%で警告';
  }

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsLanguageTitle => '言語';

  @override
  String get settingsLanguageSystem => '端末の設定に従う';

  @override
  String get settingsLanguageJapanese => '日本語';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageSaveFailed => '言語を変更できませんでした。もう一度お試しください';

  @override
  String get settingsAdPrivacyTitle => '広告';

  @override
  String get settingsAdPrivacyOpen => '広告のプライバシー設定';

  @override
  String get settingsAdPrivacyFailed => '設定を開けませんでした。通信状況を確かめて、もう一度お試しください';
}
