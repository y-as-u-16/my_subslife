import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/time/date_only.dart';

void main() {
  test('時刻が違っても、同じ日なら同じ日付とする', () {
    final morning = DateTime(2025, 6, 18);
    final night = DateTime(2025, 6, 18, 23, 59, 59);

    expect(night.dateOnly, morning);
    expect(morning.isSameDate(night), isTrue);
    expect(morning.isSameDate(DateTime(2025, 6, 19)), isFalse);
    expect(morning.isSameDate(DateTime(2024, 6, 18)), isFalse);
  });

  test('年が違えば、同じ月とはしない', () {
    final june = DateTime(2025, 6, 18);

    expect(june.isSameMonth(DateTime(2025, 6, 30, 23)), isTrue);
    expect(june.isSameMonth(DateTime(2025, 7)), isFalse);
    expect(june.isSameMonth(DateTime(2024, 6, 18)), isFalse);
  });

  test('残りの日数は時刻を見ずに数え、過ぎていれば負になる', () {
    final now = DateTime(2025, 6, 18, 23, 59);

    expect(now.daysUntil(DateTime(2025, 6, 18)), 0);
    expect(now.daysUntil(DateTime(2025, 6, 19)), 1);
    expect(now.daysUntil(DateTime(2025, 6, 17, 23)), -1);
    expect(now.daysUntil(DateTime(2026, 6, 18)), 365);
  });
}
