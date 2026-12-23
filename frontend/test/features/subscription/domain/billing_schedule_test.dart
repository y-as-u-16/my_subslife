import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/subscription/domain/billing_schedule.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

import '../../../support/samples.dart';

void main() {
  const monthly = BillingCycle.monthly;
  const yearly = BillingCycle.yearly;
  const custom = BillingCycle.custom;

  Subscription startingOn(DateTime start, BillingCycle cycle, [int? days]) =>
      subscription(
        startDate: start,
        billingCycle: cycle,
        customCycleDays: days,
      );

  group('次回請求日', () {
    final now = DateTime(2025, 6, 10, 12);

    DateTime next(DateTime start, BillingCycle cycle, [int? days]) =>
        startingOn(start, cycle, days).nextBillingDate(from: now);

    test('請求日を過ぎていれば、次の周期の日になる', () {
      expect(next(DateTime(2024, 1, 15), monthly), DateTime(2025, 6, 15));
      expect(next(DateTime(2024, 1, 9), monthly), DateTime(2025, 7, 9));
      expect(next(DateTime(2020, 3), yearly), DateTime(2026, 3));
      expect(next(DateTime(2023, 9), yearly), DateTime(2025, 9));
      expect(next(DateTime(2025, 6), custom, 7), DateTime(2025, 6, 15));
    });

    test('今日が請求日なら、時刻に関わらず今日になる', () {
      expect(next(DateTime(2024, 1, 10), monthly), DateTime(2025, 6, 10));
      expect(next(DateTime(2024, 6, 10), yearly), DateTime(2025, 6, 10));
      expect(next(DateTime(2025, 6, 3), custom, 7), DateTime(2025, 6, 10));
      expect(
        next(DateTime(2024, 1, 10, 23, 59), monthly),
        DateTime(2025, 6, 10),
      );
    });

    test('開始日が今日か未来なら、開始日になる', () {
      expect(next(DateTime(2025, 6, 10, 9), monthly), DateTime(2025, 6, 10));
      expect(next(DateTime(2026, 5, 31), monthly), DateTime(2026, 5, 31));
    });

    test('カスタムの日数が無い・0 のデータは、開始日のままで止まらずに返す', () {
      final start = DateTime(2025);
      expect(next(start, custom), start);
      expect(next(start, custom, 0), start);
    });
  });

  group('月末に始まるサブスク', () {
    test('1/31 開始の月額は、日の無い月だけ末日になり、元の日に戻る', () {
      final item = startingOn(DateTime(2026, 1, 31), monthly);

      expect(
        [
          for (final from in [
            DateTime(2026, 2),
            DateTime(2026, 3),
            DateTime(2026, 4),
            DateTime(2026, 5),
            DateTime(2028, 2),
          ])
            item.nextBillingDate(from: from),
        ],
        [
          DateTime(2026, 2, 28),
          DateTime(2026, 3, 31),
          DateTime(2026, 4, 30),
          DateTime(2026, 5, 31),
          DateTime(2028, 2, 29),
        ],
      );
    });

    test('2/29 開始の年額は、平年は 2/28、うるう年は 2/29 になる', () {
      final item = startingOn(DateTime(2024, 2, 29), yearly);

      expect(item.nextBillingDate(from: DateTime(2025)), DateTime(2025, 2, 28));
      expect(
        item.nextBillingDate(from: DateTime(2025, 3)),
        DateTime(2026, 2, 28),
      );
      expect(item.nextBillingDate(from: DateTime(2028)), DateTime(2028, 2, 29));
    });

    test('カレンダーに出る日と、次回請求日が一致する', () {
      for (final item in [
        startingOn(DateTime(2024, 1, 31), monthly),
        startingOn(DateTime(2024, 2, 29), yearly),
        startingOn(DateTime(2024, 12, 30), custom, 45),
      ]) {
        var expected = item.nextBillingDate(from: DateTime(2024));
        for (var i = 0; i < 1500; i++) {
          final day = DateTime(2024, 1, 1 + i);
          final isBilled = day == expected;
          expect(item.isBilledOn(day), isBilled, reason: '$day');
          if (isBilled) {
            expected = item.nextBillingDate(from: DateTime(2024, 1, 2 + i));
          }
        }
      }
    });
  });

  group('その日に請求があるか', () {
    final start = DateTime(2025, 1, 15, 10, 20);

    test('開始日から始まり、それより前は含まない', () {
      for (final item in [
        startingOn(start, monthly),
        startingOn(start, yearly),
        startingOn(start, custom, 10),
      ]) {
        expect(item.isBilledOn(DateTime(2025, 1, 15)), isTrue);
        expect(item.isBilledOn(DateTime(2025, 1, 14)), isFalse);
        expect(item.isBilledOn(DateTime(2024, 1, 15)), isFalse);
      }
    });

    test('カレンダーの部品が渡す UTC の日付でも、同じ日とみなす', () {
      final item = startingOn(start, monthly);
      expect(item.isBilledOn(DateTime.utc(2025, 3, 15)), isTrue);
      expect(item.isBilledOn(DateTime.utc(2025, 3, 16)), isFalse);
    });

    test('カスタムの日数が無い・0 のデータは、開始日だけを請求日とする', () {
      for (final days in [null, 0]) {
        final item = startingOn(start, custom, days);
        expect(item.isBilledOn(DateTime(2025, 1, 15)), isTrue);
        expect(item.isBilledOn(DateTime(2025, 1, 16)), isFalse);
      }
    });
  });

  group('ひと月の請求日', () {
    List<int> daysIn(DateTime month, Subscription item) =>
        item.billingDatesIn(month).map((date) => date.day).toList();

    test('1 日と末日を含み、前後の月は含まない', () {
      final month = DateTime(2025, 6, 18);
      expect(daysIn(month, startingOn(DateTime(2025), monthly)), [1]);
      expect(daysIn(month, startingOn(DateTime(2025, 1, 31), monthly)), [30]);
      expect(daysIn(month, startingOn(DateTime(2024, 6, 5), yearly)), [5]);
      expect(daysIn(month, startingOn(DateTime(2024, 7, 5), yearly)), isEmpty);
      expect(daysIn(month, startingOn(DateTime(2025, 7), monthly)), isEmpty);
    });

    test('カスタムは、その月にある回数だけ並ぶ', () {
      final item = startingOn(DateTime(2025, 6, 4), custom, 10);
      expect(daysIn(DateTime(2025, 6), item), [4, 14, 24]);
    });

    test('カスタムの日数が 0 のデータでも止まらない', () {
      final item = startingOn(DateTime(2025, 6, 4), custom, 0);
      expect(daysIn(DateTime(2025, 6), item), [4]);
      expect(daysIn(DateTime(2025, 7), item), isEmpty);
    });
  });
}
