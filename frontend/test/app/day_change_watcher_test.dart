import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/app/day_change_watcher.dart';
import 'package:subslife/core/time/day_changes.dart';

void main() {
  late DateTime now;
  late DayChanges dayChanges;
  late int changes;

  Future<void> show(WidgetTester tester) => tester.pumpWidget(
    DayChangeWatcher(dayChanges: dayChanges, child: const SizedBox()),
  );

  setUp(() {
    now = DateTime(2025, 6, 30, 23, 50);
    dayChanges = DayChanges(() => now);
    changes = 0;
    dayChanges.stream.listen((_) => changes++);
  });

  testWidgets('開いたまま 0 時を過ぎるたびに、日付の変化を伝える', (tester) async {
    await show(tester);

    now = DateTime(2025, 7);
    await tester.pump(const Duration(minutes: 10));
    expect(changes, 1);

    now = DateTime(2025, 7, 2);
    await tester.pump(const Duration(days: 1));
    expect(changes, 2);
  });

  testWidgets('裏にいる間に日付が変わったら、戻ったときに伝える', (tester) async {
    await show(tester);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }

    now = DateTime(2025, 7, 1, 8);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }

    expect(changes, 1);
  });
}
