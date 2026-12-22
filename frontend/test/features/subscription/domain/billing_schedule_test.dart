import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/subscription/domain/billing_schedule.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

import '../../../support/samples.dart';

void main() {
  group('次回請求日', () {
    final now = DateTime(2025, 6, 10, 12);

    DateTime next(DateTime start, BillingCycle cycle, [int? days]) =>
        calculateNextBillingDate(
          startDate: start,
          cycle: cycle,
          customCycleDays: days,
          now: now,
        );

    test('月額は、現在より後の最初の同じ日になる', () {
      expect(
        next(DateTime(2024, 1, 15), BillingCycle.monthly),
        DateTime(2025, 6, 15),
      );
    });

    test('当日の 0 時は過ぎているので、次の月になる', () {
      expect(
        next(DateTime(2024, 1, 10), BillingCycle.monthly),
        DateTime(2025, 7, 10),
      );
    });

    test('月末に始まる月額は、翌月にあふれた日へずれたままになる', () {
      expect(
        next(DateTime(2025, 1, 31), BillingCycle.monthly),
        DateTime(2025, 7, 3),
      );
    });

    test('年額は 1 年ずつ進める', () {
      expect(next(DateTime(2020, 3), BillingCycle.yearly), DateTime(2026, 3));
      expect(next(DateTime(2023, 9), BillingCycle.yearly), DateTime(2025, 9));
      expect(next(DateTime(2024, 9), BillingCycle.yearly), DateTime(2025, 9));
    });

    test('カスタムは日数ずつ進める', () {
      expect(
        next(DateTime(2025, 6, 1), BillingCycle.custom, 7),
        DateTime(2025, 6, 15),
      );
    });

    test('カスタムの日数が無い・0 のときは、開始日のままで止まらずに返す', () {
      final start = DateTime(2025);
      expect(next(start, BillingCycle.custom), start);
      expect(next(start, BillingCycle.custom, 0), start);
    });

    test('未来の開始日は、そのまま次回請求日になる', () {
      final start = DateTime(2026, 5, 31);
      expect(next(start, BillingCycle.monthly), start);
    });
  });

  group('その日に請求があるか', () {
    final start = DateTime(2025, 1, 15);

    test('次回請求日は、周期に関わらず請求日になる', () {
      final item = subscription(
        startDate: start,
        nextBillingDate: DateTime(2025, 2, 20, 9),
      );
      expect(item.isBilledOn(DateTime(2025, 2, 20)), isTrue);
    });

    test('月額は毎月同じ日で、開始日より前は含まない', () {
      final item = subscription(startDate: start);
      expect(item.isBilledOn(DateTime(2025, 3, 15)), isTrue);
      expect(item.isBilledOn(DateTime(2025, 3, 16)), isFalse);
      expect(item.isBilledOn(DateTime(2024, 12, 15)), isFalse);
    });

    test('年額は毎年同じ月日', () {
      final item = subscription(
        startDate: start,
        billingCycle: BillingCycle.yearly,
      );
      expect(item.isBilledOn(DateTime(2026, 1, 15)), isTrue);
      expect(item.isBilledOn(DateTime(2026, 2, 15)), isFalse);
    });

    test('カスタムは日数ごとで、開始日そのものは含まない', () {
      final item = subscription(
        startDate: start,
        nextBillingDate: DateTime(2025, 2, 4),
        billingCycle: BillingCycle.custom,
        customCycleDays: 10,
      );
      expect(item.isBilledOn(start), isFalse);
      expect(item.isBilledOn(DateTime(2025, 1, 25)), isTrue);
      expect(item.isBilledOn(DateTime(2025, 1, 26)), isFalse);
    });

    test('カスタムの日数が無ければ、繰り返しの請求日は無い', () {
      final item = subscription(
        startDate: start,
        billingCycle: BillingCycle.custom,
      );
      expect(item.isBilledOn(DateTime(2025, 1, 25)), isFalse);
    });
  });
}
