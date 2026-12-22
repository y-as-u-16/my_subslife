import 'package:subslife/features/subscription/domain/subscription.dart';

extension SubscriptionSummary on Iterable<Subscription> {
  List<Subscription> get active => withStatus(SubscriptionStatus.active);

  List<Subscription> withStatus(SubscriptionStatus status) =>
      where((item) => item.status == status).toList();

  double get totalMonthlyPrice =>
      fold(0, (sum, item) => sum + item.monthlyPrice);

  /// 契約中のうち、[now] から 7 日以内に請求されるもの。
  List<Subscription> billedWithinWeek(DateTime now) {
    final oneWeekLater = now.add(const Duration(days: 7));
    return active
        .where(
          (item) =>
              item.nextBillingDate.isAfter(now) &&
              item.nextBillingDate.isBefore(oneWeekLater),
        )
        .toList();
  }
}
