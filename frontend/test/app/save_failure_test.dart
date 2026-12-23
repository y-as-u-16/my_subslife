import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/failing_preferences.dart';
import '../support/legacy_database.dart';
import '../support/test_app.dart';

/// 保存できなかったことを知らせ、入力や表示を失わずにやり直せることを確かめる。
void main() {
  late TestApp app;

  setUp(() async {
    app = await TestApp.prepare();
  });

  tearDown(() => app.dispose());

  final todayExpense = expenseRow(date: '2025-06-18T09:00:00.000');

  Future<void> rename(WidgetTester tester, String from, String to) => tester
      .runAsync(() => app.database.execute('ALTER TABLE $from RENAME TO $to'));

  group('支出', () {
    const saveError = '支出を保存できませんでした。もう一度お試しください';

    testWidgets('追加できなければ、入力を残したまま知らせ、直れば 1 件だけ保存できる', (tester) async {
      await tester.runAsync(app.database.create);
      await app.launch(tester);
      await openTab(tester, '家計簿');
      await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
      await rename(tester, 'expense_entries', 'hidden');
      await tester.enterText(find.byType(TextFormField).at(0), '500');
      await tester.enterText(find.byType(TextFormField).at(1), 'コーヒー');
      await tapAndSettle(tester, find.text('追加する'));

      expect(find.text(saveError), findsOneWidget);
      expect(find.text('支出を追加しました'), findsNothing);
      expect(find.text('支出追加'), findsOneWidget);
      expect(find.text('コーヒー'), findsOneWidget);

      await rename(tester, 'hidden', 'expense_entries');
      await waitForSnackBarToClose(tester);
      await tapAndSettle(tester, find.text('追加する'));

      expect(find.text('支出を追加しました'), findsOneWidget);
      expect(await app.rows(tester, 'expense_entries'), hasLength(1));
    });

    testWidgets('更新できなければ、フォームを閉じずに知らせ、一覧は元のまま', (tester) async {
      await tester.runAsync(
        () => app.database.create(expenses: [todayExpense]),
      );
      await app.launch(tester);
      await openTab(tester, '家計簿');
      await tapAndSettle(tester, find.text('ランチ'));
      await tapAndSettle(tester, find.text('編集'));
      await rename(tester, 'expense_entries', 'hidden');
      await tester.enterText(find.byType(TextFormField).at(1), 'ディナー');
      await tapAndSettle(tester, find.text('更新する'));

      expect(find.text(saveError), findsOneWidget);
      expect(find.text('支出編集'), findsOneWidget);
      expect(find.text('ディナー'), findsOneWidget);

      await tapAndSettle(tester, find.byType(BackButton));
      expect(find.text('ランチ'), findsOneWidget);
    });

    testWidgets('削除できなければ知らせ、一覧に残す', (tester) async {
      await tester.runAsync(
        () => app.database.create(expenses: [todayExpense]),
      );
      await app.launch(tester);
      await openTab(tester, '家計簿');
      await tapAndSettle(tester, find.text('ランチ'));
      await tapAndSettle(tester, find.text('削除'));
      await rename(tester, 'expense_entries', 'hidden');
      await tapAndSettle(tester, find.text('削除').last);

      expect(find.text('支出を削除できませんでした。もう一度お試しください'), findsOneWidget);
      expect(find.text('支出を削除しました'), findsNothing);
      expect(find.text('ランチ'), findsOneWidget);
    });
  });

  testWidgets('サブスクを削除できなければ、編集画面のまま知らせる', (tester) async {
    await tester.runAsync(
      () => app.database.create(subscriptions: [subscriptionRow()]),
    );
    await app.launch(tester);
    await openTab(tester, 'サブスク');
    await tapAndSettle(tester, find.text('Netflix'));
    await rename(tester, 'subscriptions', 'hidden');
    await tapAndSettle(tester, find.byIcon(Icons.delete_outline_rounded));
    await tapAndSettle(tester, find.text('削除'));

    expect(find.text('サブスクリプションを削除できませんでした。もう一度お試しください'), findsOneWidget);
    expect(find.text('サブスク編集'), findsOneWidget);
  });

  group('予算の設定', () {
    const saveError = '予算の設定を保存できませんでした。もう一度お試しください';
    late FailingPreferences preferences;

    Future<void> openWithBrokenStorage(WidgetTester tester) async {
      preferences = FailingPreferences.install()..isFailing = false;
      await app.launch(tester);
      await tapAndSettle(tester, find.byTooltip('予算設定'));
      preferences.isFailing = true;
    }

    testWidgets('よく使う金額を保存できなければ知らせ、元の予算のままにする', (tester) async {
      await openWithBrokenStorage(tester);

      await tapAndSettle(tester, find.text('節約志向'));

      expect(find.text(saveError), findsOneWidget);
      expect(find.text('100,000円'), findsNWidgets(2));

      await tapAndSettle(tester, find.text('予算を変更'));
      expect(find.widgetWithText(TextFormField, '100,000'), findsOneWidget);
    });

    testWidgets('金額を保存できなければ知らせ、直ればやり直せる', (tester) async {
      await openWithBrokenStorage(tester);

      await tapAndSettle(tester, find.text('予算を変更'));
      await tester.enterText(find.byType(TextFormField), '5000');
      await tapAndSettle(tester, find.text('保存'));

      expect(find.text(saveError), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '5,000'), findsOneWidget);

      preferences.isFailing = false;
      await tapAndSettle(tester, find.text('保存'));
      expect(find.text('5,000円'), findsOneWidget);
    });

    testWidgets('通知を保存できなければ知らせ、スイッチは元のまま', (tester) async {
      await openWithBrokenStorage(tester);

      await tapAndSettle(tester, find.byType(Switch));

      expect(find.text(saveError), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    });

    testWidgets('警告の割合を保存できなければ知らせ、元の割合に戻す', (tester) async {
      await openWithBrokenStorage(tester);

      await tester.drag(find.byType(Slider), const Offset(-500, 0));
      await settle(tester);

      expect(find.text(saveError), findsOneWidget);
      expect(find.text('予算の80%で警告'), findsOneWidget);
    });
  });
}
