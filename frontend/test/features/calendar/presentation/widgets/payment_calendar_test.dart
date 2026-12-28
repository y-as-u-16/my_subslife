import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/app_theme.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/calendar/presentation/widgets/payment_calendar.dart';

import '../../../../support/localized_app.dart';
import '../../../../support/samples.dart';

enum _Mark { today, selected, billing, expense }

void main() {
  final today = DateTime(2025, 6, 18, 10);
  final otherDay = DateTime(2025, 6, 12);

  setUpAll(() => initializeDateFormatting('ja_JP'));

  Future<void> show(
    WidgetTester tester, {
    DateTime? now,
    DateTime? selectedDay,
    List<CalendarEvent> events = const [],
    double textScale = 1,
    ThemeData? theme,
  }) => tester.pumpWidget(
    LocalizedApp(
      theme: theme ?? AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: SingleChildScrollView(
          child: PaymentCalendar(
            firstDay: DateTime(2020),
            lastDay: DateTime(2030, 12, 31),
            focusedDay: today,
            today: now ?? today,
            selectedDay: selectedDay ?? today,
            eventsOn: (day) => [
              for (final event in events)
                if (DateUtils.isSameDay(event.date, day)) event,
            ],
            onDaySelected: (_, _) {},
            onPageChanged: (_) {},
          ),
        ),
      ),
    ),
  );

  Finder boxesOf(int day, {required bool aroundNumber}) {
    final number = find.text('$day');
    final column = find.ancestor(of: number, matching: find.byType(Column));
    final around = find.ancestor(
      of: number,
      matching: find.byType(DecoratedBox),
    );
    return find.descendant(
      of: column.first,
      matching: find.byElementPredicate(
        (element) =>
            element.widget is DecoratedBox &&
            around.evaluate().contains(element) == aroundNumber,
      ),
    );
  }

  List<BoxDecoration> decorations(
    WidgetTester tester,
    int day, {
    required bool aroundNumber,
  }) => [
    for (final box in tester.widgetList<DecoratedBox>(
      boxesOf(day, aroundNumber: aroundNumber),
    ))
      box.decoration as BoxDecoration,
  ];

  Set<_Mark> marksOn(WidgetTester tester, int day, AppColors colors) {
    final around = decorations(tester, day, aroundNumber: true);
    final below = decorations(tester, day, aroundNumber: false);
    return {
      if (around.any((box) => box.color == colors.key)) _Mark.today,
      if (around.any((box) => box.border?.top.color == colors.key))
        _Mark.selected,
      if (around.any((box) => box.color == colors.coin)) _Mark.billing,
      if (below.any((box) => box.color == colors.key)) _Mark.expense,
    };
  }

  Color? numberColor(WidgetTester tester, int day) =>
      tester.widget<Text>(find.text('$day')).style?.color;

  for (final (themeName, theme, colors) in [
    ('ライト', AppTheme.light, AppColors.light),
    ('ダーク', AppTheme.dark, AppColors.dark),
  ]) {
    for (final state in [
      <_Mark>{},
      {_Mark.today},
      {_Mark.selected},
      {_Mark.today, _Mark.selected},
    ]) {
      for (final payments in [
        <_Mark>{},
        {_Mark.billing},
        {_Mark.expense},
        {_Mark.billing, _Mark.expense},
      ]) {
        final marks = {...state, ...payments};
        final name = marks.isEmpty
            ? '印なし'
            : marks.map((mark) => mark.name).join('・');

        testWidgets('$themeNameで、$nameの印がすべて出て、ほかの印は出ない', (tester) async {
          final day = marks.contains(_Mark.today) ? today : otherDay;
          await show(
            tester,
            theme: theme,
            selectedDay: marks.contains(_Mark.selected)
                ? day
                : DateTime(2025, 6, 25),
            events: [
              if (marks.contains(_Mark.billing))
                SubscriptionEvent(subscription(), date: day),
              if (marks.contains(_Mark.expense))
                ExpenseEvent(expense(date: day), amount: yen(1200)),
            ],
          );

          expect(marksOn(tester, day.day, colors), marks);
          expect(
            numberColor(tester, day.day),
            marks.contains(_Mark.today)
                ? colors.onKey
                : marks.contains(_Mark.billing)
                ? colors.onCoin
                : colors.text,
          );
        });
      }
    }
  }

  testWidgets('今日の丸は、選択中の輪とコインを隠さず、すき間で分かれる', (tester) async {
    await show(
      tester,
      theme: AppTheme.dark,
      events: [SubscriptionEvent(subscription(), date: today)],
    );

    final boxes = boxesOf(18, aroundNumber: true);
    final [circle, disc] = decorations(tester, 18, aroundNumber: true);
    final gap = disc.border!.top;
    expect(gap.color, AppColors.dark.surface);
    expect(gap.width, greaterThanOrEqualTo(1));
    expect(gap.strokeAlign, BorderSide.strokeAlignOutside);

    final insideOfRing =
        tester.getSize(boxes.first).width - circle.border!.top.width * 2;
    final discWithGap = tester.getSize(boxes.last).width + gap.width * 2;
    expect(circle.color, AppColors.dark.coin);
    expect(discWithGap, lessThan(insideOfRing));
  });

  testWidgets('文字を大きくしても、今日の数字は切れずに緑の丸に収まる', (tester) async {
    await show(tester, textScale: 3.1);

    final disc = tester.getRect(boxesOf(18, aroundNumber: true).last);
    final number = tester.getRect(find.text('18'));
    expect(disc.contains(number.topLeft), isTrue);
    expect(disc.contains(number.bottomRight), isTrue);

    final paragraph = tester.renderObject<RenderParagraph>(find.text('18'));
    expect(
      paragraph.size.width,
      greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity)),
    );
  });

  testWidgets('文字を大きくすると、今日の数字もほかの日と同じだけ大きくなる', (tester) async {
    await show(
      tester,
      now: DateTime(2025, 6, 8),
      selectedDay: otherDay,
      textScale: 3.1,
    );

    expect(
      tester.getRect(find.text('8')).width,
      moreOrLessEquals(tester.getRect(find.text('9')).width),
    );
  });

  testWidgets('日付が変わると、今日の印が次の日へ移る', (tester) async {
    await show(tester, selectedDay: otherDay);
    expect(marksOn(tester, 18, AppColors.light), {_Mark.today});

    await show(tester, selectedDay: otherDay, now: DateTime(2025, 6, 19));
    expect(marksOn(tester, 18, AppColors.light), isEmpty);
    expect(marksOn(tester, 19, AppColors.light), {_Mark.today});
  });

  group('読み上げ', () {
    Matcher reads(String label, {required bool isSelected}) => isSemantics(
      label: label,
      hasSelectedState: true,
      isSelected: isSelected,
      hasTapAction: true,
    );

    SemanticsNode nodeOf(WidgetTester tester, String date) =>
        tester.getSemantics(find.bySemanticsLabel(RegExp(date)));

    testWidgets('今日を選んでいるときは、今日と選択中の両方が伝わる', (tester) async {
      await show(tester);
      expect(
        nodeOf(tester, '6月18日'),
        reads('水曜日, 2025年6月18日\n今日', isSelected: true),
      );
      expect(
        nodeOf(tester, '6月12日'),
        reads('木曜日, 2025年6月12日', isSelected: false),
      );
    });

    testWidgets('別の日を選ぶと、今日と選択中が別々に伝わる', (tester) async {
      await show(tester, selectedDay: otherDay);
      expect(
        nodeOf(tester, '6月18日'),
        reads('水曜日, 2025年6月18日\n今日', isSelected: false),
      );
      expect(
        nodeOf(tester, '6月12日'),
        reads('木曜日, 2025年6月12日', isSelected: true),
      );
    });
  });
}
