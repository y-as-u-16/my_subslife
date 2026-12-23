import 'package:subslife/core/time/date_only.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

/// 開始日から周期ごとに進めて、[now] 以降で最初の請求日を返す。
DateTime calculateNextBillingDate({
  required DateTime startDate,
  required BillingCycle cycle,
  required DateTime now,
  int? customCycleDays,
}) {
  final days = customCycleDays ?? 0;
  if (cycle == BillingCycle.custom && days <= 0) return startDate;

  var next = startDate;
  while (next.isBefore(now)) {
    next = switch (cycle) {
      BillingCycle.monthly => DateTime(next.year, next.month + 1, next.day),
      BillingCycle.yearly => DateTime(next.year + 1, next.month, next.day),
      BillingCycle.custom => next.add(Duration(days: days)),
    };
  }
  return next;
}

extension BillingDays on Subscription {
  bool isBilledOn(DateTime day) =>
      nextBillingDate.isSameDate(day) || _recursOn(day);

  bool _recursOn(DateTime day) {
    if (day.isBefore(startDate)) return false;

    switch (billingCycle) {
      case BillingCycle.monthly:
        return day.day == startDate.day;
      case BillingCycle.yearly:
        return day.day == startDate.day && day.month == startDate.month;
      case BillingCycle.custom:
        final days = customCycleDays;
        if (days == null) return false;
        final elapsed = day.difference(startDate).inDays;
        return elapsed > 0 && elapsed % days == 0;
    }
  }
}
