import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

/// 家計簿の月の移り方。今日は 2025年6月18日。
void main() {
  late TestApp app;

  setUp(() async {
    app = await TestApp.prepare();
  });

  tearDown(() => app.dispose());

  Future<void> openExpenses(WidgetTester tester) async {
    await app.launch(tester);
    await openTab(tester, '家計簿');
  }

  Future<void> move(WidgetTester tester, IconData arrow, int months) async {
    for (var i = 0; i < months; i++) {
      await tester.tap(find.byIcon(arrow));
      await tester.pump();
    }
    await settle(tester);
  }

  for (final (name, arrow, months, title, picked) in [
    ('いちばん古い日より前', Icons.chevron_left_rounded, 66, '2019年12月', '2020年1月'),
    ('1 年より先', Icons.chevron_right_rounded, 13, '2026年7月', '2026年6月'),
  ]) {
    testWidgets('$nameの月を見ていても、「月を選ぶ」が開き、選んだ月に移れる', (tester) async {
      await openExpenses(tester);
      await move(tester, arrow, months);
      expect(find.text(title), findsOneWidget);

      await tapAndSettle(tester, find.byTooltip('月を選ぶ'));
      expect(tester.takeException(), isNull);
      expect(find.byType(DatePickerDialog), findsOneWidget);

      final back = arrow == Icons.chevron_left_rounded
          ? Icons.chevron_right
          : Icons.chevron_left;
      await tapAndSettle(tester, find.byIcon(back));
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.text('10'),
        ),
      );
      await tapAndSettle(tester, find.text('OK'));
      expect(find.text(picked), findsOneWidget);
    });
  }

  testWidgets('今月を見たまま月をまたぐと、新しい月に切り替わる', (tester) async {
    await openExpenses(tester);
    expect(find.text('2025年6月'), findsOneWidget);

    leaveAndReturn(
      tester,
      whileAway: () => app.elapsed = const Duration(days: 33),
    );
    await settle(tester);

    expect(find.text('2025年7月'), findsOneWidget);
  });

  testWidgets('一度ほかの月を見てから今月に戻っても、月をまたぐと切り替わる', (tester) async {
    await openExpenses(tester);
    await move(tester, Icons.chevron_left_rounded, 1);
    await move(tester, Icons.chevron_right_rounded, 1);

    leaveAndReturn(
      tester,
      whileAway: () => app.elapsed = const Duration(days: 33),
    );
    await settle(tester);

    expect(find.text('2025年7月'), findsOneWidget);
  });

  for (final (name, arrow, title) in [
    ('過去', Icons.chevron_left_rounded, '2025年5月'),
    ('先', Icons.chevron_right_rounded, '2025年7月'),
  ]) {
    testWidgets('自分で選んだ$nameの月は、月をまたいでも動かない', (tester) async {
      await openExpenses(tester);
      await move(tester, arrow, 1);

      leaveAndReturn(
        tester,
        whileAway: () => app.elapsed = const Duration(days: 70),
      );
      await settle(tester);

      expect(find.text(title), findsOneWidget);
    });
  }
}
