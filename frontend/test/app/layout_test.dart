import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/features/currency/domain/exchange_rates.dart';

import '../support/fake_rates.dart';
import '../support/legacy_database.dart';
import '../support/localized_app.dart';
import '../support/test_app.dart';

/// 画面の大きさ・文字の拡大・明暗を変えても、はみ出しや例外が出ないことを確かめる。
/// はみ出しは例外になるので、開いて端まで動かすだけで見つかる。
void main() {
  late TestApp app;

  setUp(() async {
    app = await TestApp.prepare();
  });

  tearDown(() => app.dispose());

  List<String> tabsOf(AppLocalizations l10n) => [
    l10n.tabHome,
    l10n.tabSubscription,
    l10n.tabCalendar,
    l10n.tabExpense,
    l10n.tabAnalytics,
  ];

  Future<void> createData(WidgetTester tester) => tester.runAsync(
    () => app.database.create(
      subscriptions: [
        subscriptionRow(
          name: 'とても長い名前のサブスクリプションサービス プレミアムプラン',
          price: 1000000,
          startDate: '2025-01-20T00:00:00.000',
        ),
        subscriptionRow(id: 'sub-2', name: 'Prime', billingCycle: 'yearly'),
        subscriptionRow(
          id: 'sub-3',
          name: 'とても長い名前のドルのサブスクリプションサービス',
          price: 9999.99,
          currency: 'USD',
          startDate: '2025-01-20T00:00:00.000',
        ),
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
    Locale locale = japanese,
    ExchangeRates? rates,
  }) async {
    tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      ..platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    app.server.rates = rates;
    await app.launch(tester, deviceLocales: [locale]);
    tester.view.physicalSize = size;
    await settle(tester);
  }

  for (final (language, locale) in [('日本語', japanese), ('英語', english)]) {
    for (final (screen, size, textScale, brightness) in [
      ('小さい画面', const Size(320, 568), 1.0, Brightness.light),
      ('幅 360 の画面', const Size(360, 780), 1.0, Brightness.light),
      ('幅 402 の画面', const Size(402, 874), 1.0, Brightness.light),
      ('小さい画面と 2 倍の文字', const Size(320, 568), 2.0, Brightness.light),
      ('最大の文字とダーク', const Size(393, 852), 3.1, Brightness.dark),
      ('横向き', const Size(852, 393), 1.0, Brightness.dark),
      ('タブレット', const Size(1024, 1366), 1.0, Brightness.light),
    ]) {
      final name = '$screen（$language）';
      final l10n = lookupAppLocalizations(locale);
      final tabs = tabsOf(l10n);
      testWidgets('$nameで、5 つのタブを端まで見られる', (tester) async {
        await createData(tester);
        await launchWith(
          tester,
          size: size,
          textScale: textScale,
          brightness: brightness,
          locale: locale,
        );
        for (final tab in tabs) {
          await openTab(tester, tab);
          await scrollToEnd(tester);
        }
      });

      testWidgets('$nameで、換算した金額があっても 5 つのタブを端まで見られる', (tester) async {
        await createData(tester);
        await launchWith(
          tester,
          size: size,
          textScale: textScale,
          brightness: brightness,
          locale: locale,
          rates: yenRate(161.99),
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
          locale: locale,
        );
        for (final tab in tabs) {
          await openTab(tester, tab);
          await scrollToEnd(tester);
        }
      });

      testWidgets('$nameで、追加・詳細・設定を開ける', (tester) async {
        await createData(tester);
        await launchWith(
          tester,
          size: size,
          textScale: textScale,
          brightness: brightness,
          locale: locale,
        );

        await tapAndSettle(tester, find.byTooltip(l10n.settingsTitle));
        await tapAndSettle(tester, find.text(l10n.budgetChange));
        await scrollToEnd(tester);
        await tapAndSettle(tester, find.byType(BackButton));

        await tapAndSettle(tester, find.byTooltip(l10n.homeAddButton));
        await tapAndSettle(tester, find.text(l10n.homeAddExpense).last);
        await tester.drag(find.byType(Form), const Offset(0, -3000));
        await settle(tester);
        await tapAndSettle(tester, find.text(l10n.commonAdd));
        await tapAndSettle(tester, find.byType(BackButton));

        await openTab(tester, l10n.tabExpense);
        await tester.dragUntilVisible(
          find.text('ランチ').hitTestable(),
          find.byType(CustomScrollView),
          const Offset(0, -60),
        );
        await tapAndSettle(tester, find.text('ランチ').hitTestable());
        expect(find.text(l10n.commonEdit), findsOneWidget);
      });
    }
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

  for (final (tab, recovered) in [
    ('ホーム', '予算まで あと'),
    ('カレンダー', 'ランチ'),
    ('分析', '今月の合計'),
  ]) {
    testWidgets('$tabは、読み込めないとエラーを示し、再試行で復帰する', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          expenses: [expenseRow(date: '2025-06-18T09:00:00.000')],
        ),
      );
      await tester.runAsync(
        () => app.database.execute(
          'ALTER TABLE expense_entries RENAME TO hidden_expenses',
        ),
      );
      await app.launch(tester);
      await openTab(tester, tab);
      expect(find.text('記録を読み込めませんでした'), findsOneWidget);
      expect(find.text(recovered), findsNothing);

      await tester.runAsync(
        () => app.database.execute(
          'ALTER TABLE hidden_expenses RENAME TO expense_entries',
        ),
      );
      await tapAndSettle(tester, find.text('再試行'));
      expect(find.text('記録を読み込めませんでした'), findsNothing);
      expect(find.text(recovered), findsOneWidget);
    });
  }

  testWidgets('カレンダーは、ボタンと横の動きで見出しの月が変わる', (tester) async {
    await app.launch(tester);
    await openTab(tester, 'カレンダー');
    await tapAndSettle(tester, find.byTooltip('次の月'));
    expect(find.text('2025年7月'), findsOneWidget);
    expect(find.text('6月の支払い・0件'), findsOneWidget);

    await tester.fling(find.text('15'), const Offset(300, 0), 1000);
    await settle(tester);
    expect(find.text('2025年6月'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('前の月'));
    await tapAndSettle(tester, find.byTooltip('今日に戻る'));
    expect(find.text('2025年6月'), findsOneWidget);
  });

  testWidgets('フォームを開いたまま画面の向きを変えても、戻った一覧に戻るボタンが残らない', (tester) async {
    await app.launch(tester);
    await openTab(tester, 'サブスク');
    await tapAndSettle(tester, find.byTooltip('サブスクを追加'));
    expect(find.byType(BackButton), findsOneWidget);

    tester.view.physicalSize = const Size(852, 393);
    await settle(tester);
    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('選んでいる予算の金額が、読み上げでも分かる', (tester) async {
    await app.launch(tester);
    await tapAndSettle(tester, find.byTooltip('設定'));
    await tapAndSettle(tester, find.text('節約志向'));

    Matcher preset({required bool isSelected}) => isSemantics(
      isButton: true,
      hasSelectedState: true,
      isSelected: isSelected,
    );
    expect(tester.getSemantics(find.text('節約志向')), preset(isSelected: true));
    expect(tester.getSemantics(find.text('バランス型')), preset(isSelected: false));
  });

  testWidgets('別の日を選んでも、今日に印が残る', (tester) async {
    await app.launch(tester);
    await openTab(tester, 'カレンダー');
    await tapAndSettle(tester, find.text('12'));

    Color? numberColor(String day) =>
        tester.widget<Text>(find.text(day)).style?.color;
    expect(numberColor('18'), AppColors.light.onKey);
    expect(numberColor('12'), AppColors.light.text);
  });

  testWidgets('検索をやめると、絞り込みも外れる', (tester) async {
    await createData(tester);
    await app.launch(tester);
    await openTab(tester, 'サブスク');
    await tapAndSettle(tester, find.byTooltip('検索'));
    await tester.enterText(find.byType(TextField), 'zzz');
    await settle(tester);
    expect(find.text('検索結果が見つかりません'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('入力を消す'));
    expect(find.text('Prime'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await settle(tester);

    await tapAndSettle(tester, find.byTooltip('検索をやめる'));
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Prime'), findsOneWidget);
  });
}
