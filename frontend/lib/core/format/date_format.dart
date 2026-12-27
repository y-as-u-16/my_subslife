import 'package:intl/intl.dart';
import 'package:subslife/core/l10n/l10n.dart';

/// 表示言語に合わせた日付の形。
extension DateLabels on AppLocalizations {
  String monthLabel(DateTime date) => DateFormat.MMMM(localeName).format(date);

  /// グラフの目盛りに使う、短い月の名前。
  String shortMonthLabel(DateTime date) =>
      DateFormat.MMM(localeName).format(date);

  String yearMonthLabel(DateTime date) =>
      DateFormat.yMMMM(localeName).format(date);

  String dateLabel(DateTime date) => DateFormat.yMMMd(localeName).format(date);

  String weekdayDateLabel(DateTime date) =>
      DateFormat.MMMEd(localeName).format(date);

  /// 午前・午後で書く言語でも、端末が 24 時間表示なら [is24HourDevice] に従う。
  String dateTimeLabel(DateTime date, {required bool is24HourDevice}) {
    final localeTime = DateFormat.jm(localeName);
    final usesAmPm = localeTime.pattern?.contains('a') ?? false;
    final time = usesAmPm && !is24HourDevice ? localeTime : DateFormat('HH:mm');
    return '${dateLabel(date)} ${time.format(date)}';
  }
}
