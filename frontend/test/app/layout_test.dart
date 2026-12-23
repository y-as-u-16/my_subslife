import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/legacy_database.dart';
import '../support/test_app.dart';

/// 画面の大きさ・文字の拡大・明暗を変えても、はみ出しや例外が出ないことを確かめる。
/// はみ出しは例外になるので、開いて端まで動かすだけで見つかる。
void main() {
  late TestApp app;

  setUp(() async {
    app = await TestApp.prepare();
  });

  tearDown(() => app.dispose());

  const tabs = ['ホーム', 'サブスク', 'カレンダー', '家計簿', '分析'];

  Future<void> createData(WidgetTester tester) => tester.runAsync(
    () => app.database.create(
      subscriptions: [
        subscriptionRow(
          name: 'とても長い名前のサブスクリプションサービス プレミアムプラン',
          price: 1000000,
          nextBillingDate: '2025-06-20T00:00:00.000',
        ),
        subscriptionRow(id: 'sub-2', name: 'Prime', billingCycle: 'yearly'),
      ],
      expenses: [
        expenseRow(amount: 9999999, date: '2025-06-18T09:00:00.000'),
        expenseRow(id: 'exp-2', date: '2025-05-10T09:00:00.000'),
      ],
    ),
  );

  Future<void> scrollToEnd(WidgetTester tester) async {
    await tester.drag(
      find.byType(CustomScrollView).last,
      const Offset(0, -3000),
      warnIfMissed: false,
    );
    await settle(tester);
  }

  Future<void> launchWith(
    WidgetTester tester, {
    required Size size,
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      ..platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await app.launch(tester);
    tester.view.physicalSize = size;
    await settle(tester);
  }

  for (final (name, size, textScale, brightness) in [
    ('小さい画面', const Size(320, 568), 1.0, Brightness.light),
    ('小さい画面と 2 倍の文字', const Size(320, 568), 2.0, Brightness.light),
    ('最大の文字とダーク', const Size(393, 852), 3.1, Brightness.dark),
    ('横向き', const Size(852, 393), 1.0, Brightness.dark),
    ('タブレット', const Size(1024, 1366), 1.0, Brightness.light),
  ]) {
    testWidgets('$nameで、5 つのタブを端まで見られる', (tester) async {
      await createData(tester);
      await launchWith(
        tester,
        size: size,
        textScale: textScale,
        brightness: brightness,
      );
      for (final tab in tabs) {
        await openTab(tester, tab);
        await scrollToEnd(tester);
      }
    });

    testWidgets('$nameで、データが無くても 5 つのタブを見られる', (tester) async {
      await launchWith(
        tester,
        size: size,
        textScale: textScale,
        brightness: brightness,
      );
      for (final tab in tabs) {
        await openTab(tester, tab);
        await scrollToEnd(tester);
      }
    });

    testWidgets('$nameで、追加・詳細・予算設定を開ける', (tester) async {
      await createData(tester);
      await launchWith(
        tester,
        size: size,
        textScale: textScale,
        brightness: brightness,
      );

      await tapAndSettle(tester, find.byTooltip('予算設定'));
      await tapAndSettle(tester, find.text('予算を変更'));
      await scrollToEnd(tester);
      await tapAndSettle(tester, find.byType(BackButton));

      await tapAndSettle(tester, find.byTooltip('追加'));
      await tapAndSettle(tester, find.text('支出').last);
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await settle(tester);
      await tapAndSettle(tester, find.text('追加する'));
      await tapAndSettle(tester, find.byType(BackButton));

      await openTab(tester, '家計簿');
      await tester.dragUntilVisible(
        find.text('ランチ').hitTestable(),
        find.byType(CustomScrollView),
        const Offset(0, -60),
      );
      await tapAndSettle(tester, find.text('ランチ').hitTestable());
      expect(find.text('編集'), findsOneWidget);
    });
  }

  testWidgets('端末がダークなら、背景も暗くなる', (tester) async {
    await launchWith(
      tester,
      size: const Size(393, 852),
      brightness: Brightness.dark,
    );
    final theme = Theme.of(tester.element(find.byType(CustomScrollView)));
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor.computeLuminance(), lessThan(0.05));
  });

  testWidgets('読み込めないとホームとカレンダーもエラーを示し、再試行で復帰する', (tester) async {
    await createData(tester);
    await tester.runAsync(
      () => app.database.execute(
        'ALTER TABLE expense_entries RENAME TO hidden_expenses',
      ),
    );
    await app.launch(tester);
    expect(find.text('記録を読み込めませんでした'), findsOneWidget);
    await openTab(tester, 'カレンダー');
    expect(find.text('記録を読み込めませんでした'), findsOneWidget);

    await tester.runAsync(
      () => app.database.execute(
        'ALTER TABLE hidden_expenses RENAME TO expense_entries',
      ),
    );
    await tapAndSettle(tester, find.text('再試行'));
    expect(find.text('2025年6月'), findsOneWidget);
    expect(find.text('6月18日(水)の予定'), findsOneWidget);
  });

  testWidgets('カレンダーは、ボタンと横の動きで見出しの月が変わる', (tester) async {
    await app.launch(tester);
    await openTab(tester, 'カレンダー');
    await tapAndSettle(tester, find.byTooltip('次の月'));
    expect(find.text('2025年7月'), findsOneWidget);

    await tester.fling(find.text('15'), const Offset(300, 0), 1000);
    await settle(tester);
    expect(find.text('2025年6月'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('前の月'));
    await tapAndSettle(tester, find.byTooltip('今日に戻る'));
    expect(find.text('2025年6月'), findsOneWidget);
  });

  testWidgets('検索をやめると、絞り込みも外れる', (tester) async {
    await createData(tester);
    await app.launch(tester);
    await openTab(tester, 'サブスク');
    await tapAndSettle(tester, find.byTooltip('検索'));
    await tester.enterText(find.byType(TextField), 'zzz');
    await settle(tester);
    expect(find.text('検索結果が見つかりません'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('検索をやめる'));
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Prime'), findsOneWidget);
  });
}
