import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

/// 小さい画面では、保存ボタンまで動かすと上の入力欄が画面の外に出る。
void main() {
  late TestApp app;

  setUp(() async {
    app = await TestApp.prepare();
  });

  tearDown(() => app.dispose());

  const smallPhone = Size(375, 667);

  Future<void> save(WidgetTester tester) async {
    await tester.dragUntilVisible(
      find.text('追加する').hitTestable(),
      find.byType(Form),
      const Offset(0, -200),
    );
    await settle(tester);
    await tapAndSettle(tester, find.text('追加する'));
  }

  Future<void> openSubscriptionForm(WidgetTester tester) async {
    await app.launch(tester, size: smallPhone);
    await openTab(tester, 'サブスク');
    await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
  }

  testWidgets('サブスクは、画面の外の欄が空でも保存せず、その欄まで戻って理由を見せる', (tester) async {
    await openSubscriptionForm(tester);

    await save(tester);

    expect(find.text('サブスク追加'), findsOneWidget);
    expect(find.text('サービス名を入力してください').hitTestable(), findsOneWidget);
    expect(await app.rows(tester, 'subscriptions'), isEmpty);
  });

  testWidgets('ほかを入力して名前だけが空でも、保存せずに名前の欄まで戻る', (tester) async {
    await openSubscriptionForm(tester);
    await tester.enterText(find.byType(TextFormField).at(1), '980');

    await save(tester);

    expect(find.text('サービス名を入力してください').hitTestable(), findsOneWidget);
    expect(await app.rows(tester, 'subscriptions'), isEmpty);
  });

  testWidgets('途中の欄だけが不正なら、その欄まで戻る', (tester) async {
    await openSubscriptionForm(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Spotify');
    await tester.enterText(find.byType(TextFormField).at(1), '980');
    await tester.dragUntilVisible(
      find.text('カスタム').hitTestable(),
      find.byType(Form),
      const Offset(0, -100),
    );
    await tapAndSettle(tester, find.text('カスタム'));

    await save(tester);

    expect(find.text('周期の日数を入力してください').hitTestable(), findsOneWidget);
    expect(await app.rows(tester, 'subscriptions'), isEmpty);
  });

  testWidgets('直してもう一度押すと、入力した内容で保存できる', (tester) async {
    await openSubscriptionForm(tester);
    await save(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'Spotify');
    await tester.enterText(find.byType(TextFormField).at(1), '980');
    await save(tester);

    final row = (await app.rows(tester, 'subscriptions')).single;
    expect(row['name'], 'Spotify');
    expect(row['price'], 980.0);
  });

  testWidgets('支出も、画面の外の欄が空なら保存せず、その欄まで戻って理由を見せる', (tester) async {
    await app.launch(tester, size: smallPhone);
    await openTab(tester, '家計簿');
    await tapAndSettle(tester, find.byIcon(Icons.add_rounded));

    await save(tester);

    expect(find.text('支出追加'), findsOneWidget);
    expect(find.text('金額を入力してください').hitTestable(), findsOneWidget);
    expect(await app.rows(tester, 'expense_entries'), isEmpty);
  });
}
