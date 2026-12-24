import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/time/day_changes.dart';

void main() {
  test('日付が変わったときだけ、1 回だけ伝える', () {
    var now = DateTime(2025, 6, 18, 10);
    final dayChanges = DayChanges(() => now);
    var changes = 0;
    dayChanges.stream.listen((_) => changes++);

    now = DateTime(2025, 6, 18, 23, 59, 59);
    dayChanges.check();
    expect(changes, 0);

    now = DateTime(2025, 6, 19);
    dayChanges
      ..check()
      ..check();
    expect(changes, 1);
  });

  test('次の 0 時までの時間を返す', () {
    final dayChanges = DayChanges(() => DateTime(2025, 6, 30, 23, 30));

    expect(dayChanges.untilMidnight, const Duration(minutes: 30));
  });
}
