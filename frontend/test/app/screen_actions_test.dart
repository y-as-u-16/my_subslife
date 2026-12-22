import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_amount_card.dart';

import '../support/legacy_database.dart';
import '../support/test_app.dart';

/// ボタンやシートが、正しい画面と処理につながっていることを確かめる。
void main() {
  late TestApp app;

  setUp(() async {
    app = await TestApp.prepare();
  });

  tearDown(() => app.dispose());

  final todayExpense = expenseRow(date: '2025-06-18T09:00:00.000');

  group('削除の取り消し', () {
    testWidgets('サブスクは、確認でやめると残る', (tester) async {
      await tester.runAsync(
        () => app.database.create(subscriptions: [subscriptionRow()]),
      );
      await app.launch(tester);
      await openTab(tester, 'サブスク');
      await tapAndSettle(tester, find.text('Netflix'));
      await tapAndSettle(tester, find.byIcon(Icons.delete_outline_rounded));
      await tapAndSettle(tester, find.text('キャンセル'));

      expect(find.text('サブスク編集'), findsOneWidget);
      expect(await app.rows(tester, 'subscriptions'), hasLength(1));
    });

    testWidgets('支出は、確認でやめると残る', (tester) async {
      await tester.runAsync(
        () => app.database.create(expenses: [todayExpense]),
      );
      await app.launch(tester);
      await openTab(tester, '家計簿');
      await tapAndSettle(tester, find.text('ランチ'));
      await tapAndSettle(tester, find.text('削除'));
      await tapAndSettle(tester, find.text('キャンセル'));

      expect(find.text('支出を削除しました'), findsNothing);
      expect(find.text('ランチ'), findsOneWidget);
      expect(await app.rows(tester, 'expense_entries'), hasLength(1));
    });
  });

  group('日付の選択', () {
    Finder inPicker(Finder finder) =>
        find.descendant(of: find.byType(DatePickerDialog), matching: finder);

    testWidgets('サブスクの契約開始日は、選んだ日が表示され保存される', (tester) async {
      await app.launch(tester);
      await openTab(tester, 'サブスク');
      await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
      await tester.enterText(find.byType(TextFormField).at(0), 'Spotify');
      await tester.enterText(find.byType(TextFormField).at(1), '980');
      await tapAndSettle(tester, find.text('2025年6月18日'));
      await tapAndSettle(tester, inPicker(find.text('10')));
      await tapAndSettle(tester, find.text('OK'));
      expect(find.text('2025年6月10日'), findsOneWidget);

      await tapAndSettle(tester, find.text('追加する'));
      final row = (await app.rows(tester, 'subscriptions')).single;
      expect(row['startDate'], '2025-06-10T00:00:00.000');
      expect(row['nextBillingDate'], '2025-07-10T00:00:00.000');
    });

    testWidgets('支出の日時は、選んだ日が表示され保存される', (tester) async {
      await app.launch(tester);
      await openTab(tester, '家計簿');
      await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
      await tester.enterText(find.byType(TextFormField).at(0), '500');
      await tester.enterText(find.byType(TextFormField).at(1), 'コーヒー');
      await tapAndSettle(tester, find.text('2025年6月18日 10:00'));
      await tapAndSettle(tester, inPicker(find.text('10')));
      await tapAndSettle(tester, find.text('OK'));
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tapAndSettle(tester, find.text('OK'));
      expect(find.text('2025年6月10日 10:00'), findsOneWidget);

      await tapAndSettle(tester, find.text('追加する'));
      final row = (await app.rows(tester, 'expense_entries')).single;
      expect(row['date'], '2025-06-10T10:00:00.000');
    });

    testWidgets('家計簿は、左右のボタンと日付の選択で月が変わる', (tester) async {
      await app.launch(tester);
      await openTab(tester, '家計簿');
      expect(find.text('6月'), findsOneWidget);

      await tapAndSettle(tester, find.byIcon(Icons.chevron_right));
      expect(find.text('7月'), findsOneWidget);
      await tapAndSettle(tester, find.byIcon(Icons.chevron_left));
      expect(find.text('6月'), findsOneWidget);

      await tapAndSettle(tester, find.byIcon(Icons.calendar_month).first);
      await tapAndSettle(tester, inPicker(find.byIcon(Icons.chevron_left)));
      await tapAndSettle(tester, inPicker(find.text('10')));
      await tapAndSettle(tester, find.text('OK'));
      expect(find.text('5月'), findsOneWidget);
    });
  });

  group('画面のつながり', () {
    testWidgets('ホームの追加シートのサブスクは、サブスクのフォームを開く', (tester) async {
      await app.launch(tester);
      await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('サブスク'),
        ),
      );

      expect(find.text('サブスク追加'), findsOneWidget);
    });

    testWidgets('サブスクタブの下のボタンは、サブスクのフォームを開く', (tester) async {
      await app.launch(tester);
      await openTab(tester, 'サブスク');
      await tapAndSettle(tester, find.byIcon(Icons.add_rounded));

      expect(find.text('サブスク追加'), findsOneWidget);
    });

    testWidgets('カレンダーの予定を押すと詳細が出て、閉じられる', (tester) async {
      await tester.runAsync(
        () => app.database.create(expenses: [todayExpense]),
      );
      await app.launch(tester);
      await openTab(tester, 'カレンダー');
      await tapAndSettle(tester, find.text('ランチ'));
      expect(find.text('手入力支出'), findsOneWidget);
      expect(find.text('2025/6/18'), findsOneWidget);

      await tapAndSettle(tester, find.text('閉じる'));
      expect(find.text('手入力支出'), findsNothing);
    });

    testWidgets('サブスクから作られた支出は、押しても編集や削除を出さない', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          subscriptions: [subscriptionRow()],
          expenses: [
            expenseRow(
              description: 'Netflix の支払い',
              date: '2025-06-18T09:00:00.000',
              isSubscription: 1,
              subscriptionId: 'sub-1',
            ),
          ],
        ),
      );
      await app.launch(tester);
      await openTab(tester, '家計簿');
      await tapAndSettle(tester, find.text('Netflix の支払い'));

      expect(find.text('編集'), findsNothing);
      expect(find.text('削除'), findsNothing);
    });
  });

  group('予算の設定', () {
    testWidgets('編集をやめると、入力を捨てて元の金額に戻る', (tester) async {
      await app.launch(tester);
      await tapAndSettle(tester, find.byIcon(Icons.settings_outlined));
      await tapAndSettle(tester, find.text('予算を変更'));
      await tester.enterText(find.byType(TextFormField), '5000');
      await tapAndSettle(tester, find.text('キャンセル'));

      expect(find.byType(TextFormField), findsNothing);
      await tapAndSettle(tester, find.text('予算を変更'));
      expect(find.text('100,000'), findsOneWidget);
    });

    testWidgets('通知のスイッチは、押すとすぐ見た目も変わる', (tester) async {
      await app.launch(tester);
      await tapAndSettle(tester, find.byIcon(Icons.settings_outlined));
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

      await tapAndSettle(tester, find.byType(Switch));
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    });

    testWidgets('金額のカードは、画面の外から戻っても浮き上がり直さない', (tester) async {
      await app.launch(tester);
      await tapAndSettle(tester, find.byIcon(Icons.settings_outlined));
      tester.view.physicalSize = const Size(800, 300);
      await settle(tester);

      final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
      list.position.jumpTo(list.position.maxScrollExtent);
      await settle(tester);
      expect(find.byType(BudgetAmountCard), findsNothing);

      list.position.jumpTo(0);
      await tester.pump();
      final opacity = tester.widget<Opacity>(
        find
            .ancestor(
              of: find.byType(BudgetAmountCard),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(opacity.opacity, 1);
      await settle(tester);
    });
  });
}
