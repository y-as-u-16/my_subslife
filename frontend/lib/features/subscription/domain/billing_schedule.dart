import 'dart:math';

import 'package:subslife/core/time/date_only.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

/// 開始日と周期から求める請求日。どの画面もここの計算を使う。
///
/// 開始日も請求日に含む。返す日付はどれもその日の 0 時。
extension BillingSchedule on Subscription {
  static const _monthsPerYear = 12;

  /// [from] の日を含め、それ以降で最初の請求日。
  ///
  /// カスタムの日数が無いデータは繰り返しが分からないため、開始日を返す。
  DateTime nextBillingDate({required DateTime from}) {
    final day = from.dateOnly;
    if (!startDate.dateOnly.isBefore(day)) return startDate.dateOnly;
    return switch (billingCycle) {
      BillingCycle.monthly => _nextByMonths(day, 1),
      BillingCycle.yearly => _nextByMonths(day, _monthsPerYear),
      BillingCycle.custom => _nextByDays(day, customCycleDays ?? 0),
    };
  }

  bool isBilledOn(DateTime day) => nextBillingDate(from: day).isSameDate(day);

  /// [month] の月にある請求日を、早い順に返す。
  List<DateTime> billingDatesIn(DateTime month) {
    final dates = <DateTime>[];
    var from = DateTime(month.year, month.month);
    var date = nextBillingDate(from: from);
    while (date.isSameMonth(month) && !date.isBefore(from)) {
      dates.add(date);
      from = DateTime(date.year, date.month, date.day + 1);
      date = nextBillingDate(from: from);
    }
    return dates;
  }

  DateTime _nextByMonths(DateTime day, int monthsPerCycle) {
    final elapsedMonths =
        (day.year - startDate.year) * _monthsPerYear +
        (day.month - startDate.month);
    final months = elapsedMonths - elapsedMonths % monthsPerCycle;
    final date = _monthsAfterStart(months);
    return date.isBefore(day)
        ? _monthsAfterStart(months + monthsPerCycle)
        : date;
  }

  /// 開始日と同じ日が無い月は、その月の末日にする。
  DateTime _monthsAfterStart(int months) {
    final month = startDate.month + months;
    final lastDay = DateTime(startDate.year, month + 1, 0).day;
    return DateTime(startDate.year, month, min(startDate.day, lastDay));
  }

  DateTime _nextByDays(DateTime day, int daysPerCycle) {
    if (daysPerCycle <= 0) return startDate.dateOnly;
    final cycles = (startDate.daysUntil(day) / daysPerCycle).ceil();
    return DateTime(
      startDate.year,
      startDate.month,
      startDate.day + cycles * daysPerCycle,
    );
  }
}
