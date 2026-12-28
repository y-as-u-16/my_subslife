import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/failing_preferences.dart';
import '../support/fake_rates.dart';
import '../support/japanese_text.dart';
import '../support/legacy_database.dart';
import '../support/localized_app.dart';
import '../support/test_app.dart';

void main() {
  late TestApp app;

  Future<void> prepare([Map<String, Object> preferences = const {}]) async {
    app = await TestApp.prepare(preferences: preferences);
    addTearDown(app.dispose);
  }

  setUp(prepare);

  Future<void> createSubscriptions(
    WidgetTester tester, {
    bool hasDollars = true,
  }) => tester.runAsync(
    () => app.database.create(
      subscriptions: [
        subscriptionRow(price: 1000),
        if (hasDollars)
          subscriptionRow(
            id: 'usd',
            name: 'Claude',
            price: 20,
            currency: 'USD',
            startDate: '2025-01-20T00:00:00.000',
          ),
      ],
      expenses: [expenseRow(date: '2025-06-18T09:00:00.000')],
    ),
  );

  Future<void> addSubscription(
    WidgetTester tester, {
    required String name,
    required String price,
    String? currency,
  }) async {
    await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
    if (currency != null) await tapAndSettle(tester, find.text(currency));
    await tester.enterText(find.byType(TextFormField).at(0), name);
    await tester.enterText(find.byType(TextFormField).at(1), price);
    await tapAndSettle(tester, find.text('追加する'));
  }

  Future<void> selectDollarTotal(WidgetTester tester) async {
    await tapAndSettle(tester, find.byTooltip('設定'));
    await tester.scrollUntilVisible(find.text('米ドル（\$）'), 200);
    await tapAndSettle(tester, find.text('米ドル（\$）'));
  }

  testWidgets('円とドルを混ぜて登録でき、一覧にはそれぞれの通貨、合計には換算額が出る', (tester) async {
    app.server.rates = yenRate(160);
    await app.launch(tester);
    await openTab(tester, 'サブスク');
    await addSubscription(tester, name: 'Netflix', price: '1490');
    expect(app.server.fetchCount, 0);

    await waitForSnackBarToClose(tester);
    await addSubscription(
      tester,
      name: 'Claude',
      price: '9.99',
      currency: '米ドル（\$）',
    );

    final rows = await app.rows(tester, 'subscriptions');
    expect(rows.map((row) => (row['price'], row['currency'])), [
      (1490.0, 'JPY'),
      (9.99, 'USD'),
    ]);
    expect(app.server.fetchCount, 1);
    expect(find.text('1,490円 / 月'), findsOneWidget);
    expect(find.text('\$9.99 / 月'), findsOneWidget);
    expect(find.text('約 1,598円'), findsOneWidget);
    expect(find.text('約 3,088円'), findsOneWidget);
    expect(find.text('1ドル=160円で換算（2025年6月17日の参考レート）'), findsOneWidget);
  });

  testWidgets('円だけなら、通信も換算の表示もしない', (tester) async {
    app.server.rates = yenRate(160);
    await createSubscriptions(tester, hasDollars: false);
    await app.launch(tester);

    for (final tab in ['ホーム', 'サブスク', 'カレンダー', '家計簿', '分析']) {
      await openTab(tester, tab);
      expect(find.textContaining('約 '), findsNothing, reason: tab);
      expect(find.textContaining('レート'), findsNothing, reason: tab);
    }
    expect(app.server.fetchCount, 0);
  });

  testWidgets('一度もレートを取れていないと、合計に入っていない件数を出す', (tester) async {
    await createSubscriptions(tester);
    await app.launch(tester);
    const note = '為替レートをまだ取得できていないため、1件が合計に入っていません';
    expect(find.text(note), findsOneWidget);

    await openTab(tester, 'サブスク');
    expect(find.text('1,000円'), findsOneWidget);
    expect(find.text('\$20.00 / 月'), findsOneWidget);
    expect(find.textContaining('約 '), findsNothing);

    for (final tab in ['サブスク', 'カレンダー', '分析']) {
      await openTab(tester, tab);
      expect(find.text(note), findsOneWidget, reason: tab);
    }
    expect(find.text('エンタメ'), findsOneWidget);

    app.server.rates = yenRate(160);
    leaveAndReturn(
      tester,
      whileAway: () => app.elapsed += const Duration(minutes: 2),
    );
    await settle(tester);
    expect(find.text(note), findsNothing);
  });

  testWidgets('ドルだけでレートが無いとき、分析は「サブスクがない」と言わない', (tester) async {
    await tester.runAsync(
      () => app.database.create(
        subscriptions: [subscriptionRow(price: 20, currency: 'USD')],
      ),
    );
    await app.launch(tester);
    await openTab(tester, '分析');

    expect(find.text('サブスクリプションがありません'), findsNothing);
    expect(find.textContaining('1件が合計に入っていません'), findsNWidgets(2));
  });

  testWidgets('圏外でも、前回のレートとその日付で合計を出す', (tester) async {
    await prepare({
      'exchange_rates': jsonEncode({
        'date': '2025-06-10',
        'fetchedAt': '2025-06-10T09:00:00.000',
        'perDollar': {'JPY': 150},
      }),
    });
    await createSubscriptions(tester);
    await app.launch(tester);
    await openTab(tester, 'サブスク');

    expect(app.server.fetchCount, 1);
    expect(find.text('約 3,000円'), findsOneWidget);
    expect(find.text('約 4,000円'), findsOneWidget);
    expect(find.text('1ドル=150円で換算（2025年6月10日の参考レート）'), findsOneWidget);
  });

  testWidgets('合計の通貨は、知らせてから変え、入力済みの金額は変えない', (tester) async {
    app.server.rates = yenRate(100);
    await createSubscriptions(tester);
    await app.launch(tester);
    await selectDollarTotal(tester);
    expect(find.textContaining('支出と予算は換算されません'), findsOneWidget);
    expect(find.textContaining('1,000円の支出は\$1,000.00になり'), findsOneWidget);

    await tapAndSettle(tester, find.text('キャンセル'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('total_currency'), isNull);

    await tapAndSettle(tester, find.text('米ドル（\$）'));
    await tapAndSettle(tester, find.text('変える'));
    expect(prefs.getString('total_currency'), 'USD');
    await tapAndSettle(tester, find.byType(BackButton));

    await openTab(tester, '家計簿');
    expect(find.text('\$1,200.00'), findsWidgets);
    await openTab(tester, 'サブスク');
    expect(find.text('約 \$30.00'), findsOneWidget);
    expect(find.text('約 \$10.00'), findsOneWidget);
    expect((await app.rows(tester, 'expense_entries')).single['amount'], 1200);

    await openTab(tester, '分析');
    await tapAndSettle(tester, find.text('今月の支出'));
    expect(find.text('\$1,200.00'), findsNWidgets(2));
    await openTab(tester, 'ホーム');
    await tapAndSettle(tester, find.byTooltip('設定'));
    await tester.scrollUntilVisible(find.text('円（¥）'), 200);
    await tapAndSettle(tester, find.text('円（¥）'));
    expect(find.textContaining('\$1,000.00の支出は1,000円になり'), findsOneWidget);
  });

  testWidgets('円だけの人が合計をドルに変えると、すぐにレートを取って換算する', (tester) async {
    app.server.rates = yenRate(100);
    await createSubscriptions(tester, hasDollars: false);
    await app.launch(tester);
    expect(app.server.fetchCount, 0);

    await selectDollarTotal(tester);
    await tapAndSettle(tester, find.text('変える'));
    await tapAndSettle(tester, find.byType(BackButton));
    await openTab(tester, 'サブスク');

    expect(app.server.fetchCount, 1);
    expect(find.text('約 \$10.00'), findsNWidgets(2));
  });

  testWidgets('通貨を保存できなければ、円のまま知らせ、直れば変えられる', (tester) async {
    final preferences = FailingPreferences.install()..isFailing = false;
    await app.launch(tester);
    await selectDollarTotal(tester);
    preferences.isFailing = true;
    await tapAndSettle(tester, find.text('変える'));
    expect(find.text('通貨を変更できませんでした。もう一度お試しください'), findsOneWidget);
    expect(find.text('100,000円'), findsWidgets);

    preferences.isFailing = false;
    await waitForSnackBarToClose(tester);
    await tapAndSettle(tester, find.text('米ドル（\$）'));
    await tapAndSettle(tester, find.text('変える'));
    expect(find.text('\$600.00'), findsWidgets);
  });

  testWidgets('ホームの予定・カレンダーの予定と詳細にも、換算額を添える', (tester) async {
    app.server.rates = yenRate(160);
    await createSubscriptions(tester);
    await app.launch(tester);
    expect(find.text('\$20.00'), findsOneWidget);
    expect(find.text('約 3,200円'), findsOneWidget);

    await openTab(tester, 'カレンダー');
    await tapAndSettle(tester, find.text('20').first);
    expect(find.text('約 3,200円'), findsOneWidget);
    await tapAndSettle(tester, find.text('Claude'));
    expect(find.text('約 3,200円'), findsNWidgets(2));
  });

  testWidgets('開いたまま日付が変わると、新しいレートを取る', (tester) async {
    app.server.rates = yenRate(160);
    await createSubscriptions(tester);
    await app.launch(tester);
    expect(app.server.fetchCount, 1);

    app.elapsed += const Duration(days: 1);
    await tester.pump(const Duration(days: 1));
    await settle(tester);
    expect(app.server.fetchCount, 2);
  });

  testWidgets('合計がドルなら、支出と予算をセントまで入力できる', (tester) async {
    await prepare({'total_currency': 'USD'});
    await app.launch(tester);
    expect(find.text('\$600.00中 0%'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('設定'));
    for (final preset in ['\$300.00', '\$1,000.00', '\$1,500.00']) {
      expect(find.text(preset), findsOneWidget);
    }
    await tapAndSettle(tester, find.text('予算を変更'));
    await tester.enterText(find.byType(TextField), '1250.5');
    await tapAndSettle(tester, find.text('保存'));
    expect(find.text('\$1,250.50'), findsOneWidget);

    await tapAndSettle(tester, find.text('予算を変更'));
    expect(find.text('1,250.50'), findsOneWidget);
    await tapAndSettle(tester, find.text('保存'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble('monthly_budget'), 1250.5);
    await tapAndSettle(tester, find.byType(BackButton));
    await waitForSnackBarToClose(tester);

    await openTab(tester, '家計簿');
    await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
    await tester.enterText(find.byType(TextFormField).at(0), '9.99');
    await tester.enterText(find.byType(TextFormField).at(1), 'ランチ');
    await tapAndSettle(tester, find.text('追加する'));
    expect((await app.rows(tester, 'expense_entries')).single['amount'], 9.99);
    expect(find.text('\$9.99'), findsWidgets);
  });

  testWidgets('円のサブスクを開いて保存しても、通貨と金額は変わらない', (tester) async {
    await prepare({'total_currency': 'USD'});
    await tester.runAsync(
      () =>
          app.database.create(subscriptions: [subscriptionRow(price: 1500.5)]),
    );
    await app.launch(tester);
    await openTab(tester, 'サブスク');
    await tapAndSettle(tester, find.text('Netflix'));
    await tapAndSettle(tester, find.text('更新する'));

    final row = (await app.rows(tester, 'subscriptions')).single;
    expect((row['price'], row['currency']), (1500.5, 'JPY'));
  });

  testWidgets('ドルを円に変えると、残った小数を直すまで保存しない', (tester) async {
    await app.launch(tester);
    await openTab(tester, 'サブスク');
    await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
    await tapAndSettle(tester, find.text('米ドル（\$）'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Claude');
    await tester.enterText(find.byType(TextFormField).at(1), '9.99');
    await tapAndSettle(tester, find.text('円（¥）'));
    await tapAndSettle(tester, find.text('追加する'));

    expect(find.text('小数点以下は入力できません'), findsOneWidget);
    expect(await app.rows(tester, 'subscriptions'), isEmpty);
  });

  testWidgets('英語では、通貨の文言も英語になる', (tester) async {
    app.server.rates = yenRate(160);
    await tester.runAsync(
      () => app.database.create(
        subscriptions: [
          subscriptionRow(name: 'Claude', price: 20, currency: 'USD'),
        ],
      ),
    );
    await app.launch(tester, deviceLocales: [english]);
    await openTab(tester, 'Subs');
    expect(find.text('≈ ¥3,200'), findsNWidgets(2));
    expect(find.text('\$20.00 / mo'), findsOneWidget);
    expect(japaneseOnScreen(tester), isEmpty);

    await tapAndSettle(tester, find.text('Claude'));
    expect(find.text('US dollar (\$)'), findsOneWidget);
    expect(japaneseOnScreen(tester), isEmpty);
  });
}
