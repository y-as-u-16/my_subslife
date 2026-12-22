import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/legacy_database.dart';
import '../support/test_app.dart';

/// 画面の操作から保存されるデータまでを通しで確かめる。
/// 構成を組み替えても、ここの期待値は変えない。
void main() {
  late TestApp app;
  final now = TestApp.now;
  final today = DateTime(now.year, now.month, now.day);

  setUp(() async {
    app = await TestApp.prepare();
  });

  tearDown(() => app.dispose());

  group('組み替え前のデータ', () {
    testWidgets('サブスクを表示・編集・削除できる', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          subscriptions: [subscriptionRow(memo: '家族プラン')],
        ),
      );
      await app.launch(tester);
      await openTab(tester, 'サブスク');

      expect(find.text('Netflix'), findsOneWidget);
      expect(find.text('次回: 2/15'), findsOneWidget);
      expect(find.text('¥1,490'), findsOneWidget);

      await tapAndSettle(tester, find.text('Netflix'));
      expect(find.text('サブスク編集'), findsOneWidget);
      expect(find.text('家族プラン'), findsOneWidget);
      expect(find.text('2025年1月15日'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(1), '1980');
      await tapAndSettle(tester, find.text('更新する'));
      expect(find.text('サブスクリプションを更新しました'), findsOneWidget);
      expect(find.text('¥1,980'), findsOneWidget);

      final updated = await _rows(tester, app, 'subscriptions');
      expect(updated.single['price'], 1980.0);
      expect(updated.single['startDate'], '2025-01-15T10:20:30.123456');
      expect(updated.single['createdAt'], '2025-01-15T10:20:30.123456');
      expect(updated.single['updatedAt'], startsWith('2025-06-18T10:00'));

      await tapAndSettle(tester, find.text('Netflix'));
      await tapAndSettle(tester, find.byIcon(Icons.delete_outline_rounded));
      expect(find.text('Netflix を削除しますか？\nこの操作は取り消せません。'), findsOneWidget);
      await tapAndSettle(tester, find.text('削除'));

      expect(find.text('サブスクリプションがありません'), findsOneWidget);
      expect(await _rows(tester, app, 'subscriptions'), isEmpty);
    });

    testWidgets('支出を表示・編集・削除できる', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          expenses: [
            expenseRow(date: isoDate(today.add(const Duration(hours: 9)))),
          ],
        ),
      );
      await app.launch(tester);
      await openTab(tester, '家計簿');

      expect(find.text('ランチ'), findsOneWidget);
      expect(find.text('¥1,200'), findsOneWidget);

      await tapAndSettle(tester, find.text('ランチ'));
      await tapAndSettle(tester, find.text('編集'));
      expect(find.text('支出編集'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '1500.5');
      await tapAndSettle(tester, find.text('更新する'));
      expect(find.text('支出を更新しました'), findsOneWidget);

      final updated = await _rows(tester, app, 'expense_entries');
      expect(updated.single['amount'], 1500.5);
      expect(updated.single['isSubscription'], 0);
      expect(updated.single['createdAt'], '2025-01-20T12:00:00.000');

      await tapAndSettle(tester, find.text('ランチ'));
      await tapAndSettle(tester, find.text('削除'));
      expect(find.text('ランチ を削除しますか？'), findsOneWidget);
      await tapAndSettle(tester, find.text('削除').last);

      expect(find.text('支出を削除しました'), findsOneWidget);
      expect(find.text('支出データがありません'), findsOneWidget);
      expect(await _rows(tester, app, 'expense_entries'), isEmpty);
    });
  });

  group('サブスクの追加', () {
    Future<void> openForm(WidgetTester tester) async {
      await app.launch(tester);
      await openTab(tester, 'サブスク');
      await tapAndSettle(tester, find.byIcon(Icons.add));
      expect(find.text('サブスク追加'), findsOneWidget);
    }

    testWidgets('今日から始まる月額は、次回請求日が翌月の同じ日になる', (tester) async {
      await openForm(tester);
      await tester.enterText(find.byType(TextFormField).at(0), ' Spotify ');
      await tester.enterText(find.byType(TextFormField).at(1), '980');
      await tapAndSettle(tester, find.text('追加する'));

      expect(find.text('サブスクリプションを追加しました'), findsOneWidget);
      final row = (await _rows(tester, app, 'subscriptions')).single;
      expect(row['name'], 'Spotify');
      expect(row['price'], 980.0);
      expect(row['currency'], 'JPY');
      expect(row['billingCycle'], 'monthly');
      expect(row['customCycleDays'], isNull);
      expect(row['category'], 'entertainment');
      expect(row['status'], 'active');
      expect(row['memo'], isNull);
      expect(row['id'], hasLength(36));
      expect(
        row['nextBillingDate'],
        isoDate(DateTime(now.year, now.month + 1, now.day)),
      );
    });

    testWidgets('今日から始まる年額は、次回請求日が翌年の同じ日になる', (tester) async {
      await openForm(tester);
      await tester.enterText(find.byType(TextFormField).at(0), 'Prime');
      await tester.enterText(find.byType(TextFormField).at(1), '5900');
      await tapAndSettle(tester, find.text('年額'));
      await tapAndSettle(tester, find.text('追加する'));

      final row = (await _rows(tester, app, 'subscriptions')).single;
      expect(row['billingCycle'], 'yearly');
      expect(
        row['nextBillingDate'],
        isoDate(DateTime(now.year + 1, now.month, now.day)),
      );
    });

    testWidgets('カスタム周期は日数を保存し、次回請求日を日数分だけ進める', (tester) async {
      await openForm(tester);
      await tester.enterText(find.byType(TextFormField).at(0), 'コンタクト');
      await tester.enterText(find.byType(TextFormField).at(1), '3000');
      await tapAndSettle(tester, find.text('カスタム'));
      await tapAndSettle(tester, find.text('追加する'));
      expect(find.text('周期の日数を入力してください'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(2), '14');
      await tapAndSettle(tester, find.text('追加する'));

      final row = (await _rows(tester, app, 'subscriptions')).single;
      expect(row['customCycleDays'], 14);
      final start = DateTime.parse(row['startDate']! as String);
      expect(
        row['nextBillingDate'],
        isoDate(start.add(const Duration(days: 14))),
      );
    });

    testWidgets('不正な入力では保存せず、項目ごとに理由を示す', (tester) async {
      await openForm(tester);
      await tapAndSettle(tester, find.text('追加する'));
      expect(find.text('サービス名を入力してください'), findsOneWidget);
      expect(find.text('料金を入力してください'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'あ' * 51);
      await tester.enterText(find.byType(TextFormField).at(1), '0');
      await tapAndSettle(tester, find.text('追加する'));
      expect(find.text('サービス名は50文字以内で入力してください'), findsOneWidget);
      expect(find.text('正しい料金を入力してください'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(1), '1000001');
      await tapAndSettle(tester, find.text('追加する'));
      expect(find.text('料金は100万円以下で入力してください'), findsOneWidget);

      expect(await _rows(tester, app, 'subscriptions'), isEmpty);
    });

    testWidgets('保存に失敗すると入力を残したまま知らせ、直れば保存できる', (tester) async {
      await tester.runAsync(app.database.create);
      await openForm(tester);
      await tester.runAsync(
        () => app.database.execute(
          'ALTER TABLE subscriptions RENAME TO hidden_subscriptions',
        ),
      );
      await tester.enterText(find.byType(TextFormField).at(0), 'Spotify');
      await tester.enterText(find.byType(TextFormField).at(1), '980');
      await tapAndSettle(tester, find.text('追加する'));

      expect(find.textContaining('エラーが発生しました: '), findsOneWidget);
      expect(find.text('サブスク追加'), findsOneWidget);
      expect(find.text('Spotify'), findsOneWidget);

      await tester.runAsync(
        () => app.database.execute(
          'ALTER TABLE hidden_subscriptions RENAME TO subscriptions',
        ),
      );
      await waitForSnackBarToClose(tester);
      await tapAndSettle(tester, find.text('追加する'));
      expect(await _rows(tester, app, 'subscriptions'), hasLength(1));
    });
  });

  group('支出の追加', () {
    testWidgets('ホームの追加ボタンから記録でき、ホームの合計に出る', (tester) async {
      await app.launch(tester);
      await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
      expect(find.text('新規追加'), findsOneWidget);
      await tapAndSettle(tester, find.text('支出'));
      expect(find.text('支出追加'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), '2400');
      await tester.enterText(find.byType(TextFormField).at(1), 'ディナー');
      await tapAndSettle(tester, find.text('食費'));
      await tapAndSettle(tester, find.text('追加する'));

      expect(find.text('支出を追加しました'), findsOneWidget);
      expect(find.text('2,400'), findsOneWidget);
      expect(find.text('予算の 2%'), findsOneWidget);
      expect(find.text('ディナー'), findsOneWidget);

      final row = (await _rows(tester, app, 'expense_entries')).single;
      expect(row['amount'], 2400.0);
      expect(row['category'], 'food');
      expect(row['description'], 'ディナー');
      expect(row['isSubscription'], 0);
      expect(row['subscriptionId'], isNull);
      expect(row['aiSuggested'], 0);
    });

    testWidgets('不正な入力では保存せず、項目ごとに理由を示す', (tester) async {
      await app.launch(tester);
      await openTab(tester, '家計簿');
      await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
      await tapAndSettle(tester, find.text('追加する'));
      expect(find.text('金額を入力してください'), findsOneWidget);
      expect(find.text('説明を入力してください'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), '0');
      await tapAndSettle(tester, find.text('追加する'));
      expect(find.text('正しい金額を入力してください'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), '10000001');
      await tapAndSettle(tester, find.text('追加する'));
      expect(find.text('金額は1,000万円以下で入力してください'), findsOneWidget);
      expect(await _rows(tester, app, 'expense_entries'), isEmpty);
    });

    testWidgets('保存に失敗しても完了と表示され、家計簿はエラー表示になる', (tester) async {
      await tester.runAsync(app.database.create);
      await app.launch(tester);
      await openTab(tester, '家計簿');
      await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
      await tester.runAsync(
        () => app.database.execute(
          'ALTER TABLE expense_entries RENAME TO hidden_expenses',
        ),
      );
      await tester.enterText(find.byType(TextFormField).at(0), '500');
      await tester.enterText(find.byType(TextFormField).at(1), 'コーヒー');
      await tapAndSettle(tester, find.text('追加する'));

      expect(find.text('支出を追加しました'), findsOneWidget);
      expect(find.text('エラーが発生しました'), findsOneWidget);
      expect(find.textContaining('支出の追加に失敗しました: '), findsOneWidget);
    });
  });

  group('読み込みの失敗', () {
    testWidgets('サブスクはエラーを示し、再試行で復帰する', (tester) async {
      await tester.runAsync(
        () => app.database.create(subscriptions: [subscriptionRow()]),
      );
      await tester.runAsync(
        () => app.database.execute(
          'ALTER TABLE subscriptions RENAME TO hidden_subscriptions',
        ),
      );
      await app.launch(tester);
      await openTab(tester, 'サブスク');
      expect(find.text('エラーが発生しました'), findsOneWidget);
      expect(find.textContaining('サブスクリプションの読み込みに失敗しました: '), findsOneWidget);

      await tapAndSettle(tester, find.text('再試行'));
      expect(find.text('エラーが発生しました'), findsOneWidget);

      await tester.runAsync(
        () => app.database.execute(
          'ALTER TABLE hidden_subscriptions RENAME TO subscriptions',
        ),
      );
      await tapAndSettle(tester, find.text('再試行'));
      expect(find.text('Netflix'), findsOneWidget);
    });

    testWidgets('家計簿はエラーを示し、再試行で復帰する', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          expenses: [
            expenseRow(date: isoDate(today.add(const Duration(hours: 9)))),
          ],
        ),
      );
      await tester.runAsync(
        () => app.database.execute(
          'ALTER TABLE expense_entries RENAME TO hidden_expenses',
        ),
      );
      await app.launch(tester);
      await openTab(tester, '家計簿');
      expect(find.textContaining('支出データの読み込みに失敗しました: '), findsOneWidget);

      await tester.runAsync(
        () => app.database.execute(
          'ALTER TABLE hidden_expenses RENAME TO expense_entries',
        ),
      );
      await tapAndSettle(tester, find.text('再試行'));
      expect(find.text('ランチ'), findsOneWidget);
    });
  });

  group('集計の表示', () {
    testWidgets('ホームは月額換算と今月の支出を合算し、予算の判定を出す', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          subscriptions: [
            subscriptionRow(price: 1000),
            subscriptionRow(
              id: 'sub-2',
              name: 'Prime',
              price: 6000,
              billingCycle: 'yearly',
              nextBillingDate: isoDate(today.add(const Duration(days: 3))),
            ),
            subscriptionRow(
              id: 'sub-3',
              name: 'Weekly',
              price: 700,
              billingCycle: 'custom',
              customCycleDays: 7,
            ),
            subscriptionRow(id: 'sub-4', price: 9999, status: 'cancelled'),
            subscriptionRow(id: 'sub-5', price: 8888, status: 'trial'),
          ],
          expenses: [
            expenseRow(
              amount: 80000,
              date: isoDate(DateTime(now.year, now.month, 1, 8)),
            ),
            expenseRow(
              id: 'exp-2',
              amount: 7777,
              date: isoDate(DateTime(now.year, now.month - 2, 10)),
            ),
          ],
        ),
      );
      await app.launch(tester);

      // 1000 + 6000/12 + 700/(7/30) = 4500
      expect(find.text('84,500'), findsOneWidget);
      expect(find.text('¥4,500'), findsOneWidget);
      expect(find.text('¥54,000'), findsOneWidget);
      expect(find.text('予算の 85%'), findsOneWidget);
      expect(find.text('注意'), findsOneWidget);
      expect(find.text('Prime'), findsOneWidget);
      expect(find.text('2日後'), findsOneWidget);
      expect(find.text('1件'), findsOneWidget);
    });

    testWidgets('前月末日の日中の支出は、今月にも数えられる', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          expenses: [
            expenseRow(
              amount: 300,
              date: isoDate(DateTime(now.year, now.month, 0, 12)),
            ),
            expenseRow(
              id: 'exp-2',
              amount: 50,
              date: isoDate(DateTime(now.year, now.month, 0)),
            ),
          ],
        ),
      );
      await app.launch(tester);
      await openTab(tester, '家計簿');
      expect(find.text('300'), findsOneWidget);

      await tapAndSettle(tester, find.byIcon(Icons.chevron_left));
      expect(find.text('350'), findsOneWidget);
    });

    testWidgets('カレンダーは契約開始日と同じ日に支払いを出し、開始前には出さない', (tester) async {
      final start = DateTime(now.year - 1, now.month, now.day);
      await tester.runAsync(
        () => app.database.create(
          subscriptions: [
            subscriptionRow(
              startDate: isoDate(start),
              nextBillingDate: isoDate(
                DateTime(now.year, now.month + 1, now.day),
              ),
            ),
            subscriptionRow(
              id: 'sub-2',
              name: '来年から',
              startDate: isoDate(DateTime(now.year + 1, now.month, now.day)),
              nextBillingDate: isoDate(
                DateTime(now.year + 1, now.month, now.day),
              ),
            ),
          ],
        ),
      );
      await app.launch(tester);
      await openTab(tester, 'カレンダー');

      expect(
        find.text('${DateFormat('M/d (E)', 'ja').format(now)} の予定'),
        findsOneWidget,
      );
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.text('来年から'), findsNothing);
      expect(find.text('0件'), findsOneWidget);
    });

    testWidgets('分析は契約の金額をカテゴリごとに合計し、支出にも切り替えられる', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          subscriptions: [
            subscriptionRow(price: 1000),
            subscriptionRow(
              id: 'sub-2',
              price: 12000,
              billingCycle: 'yearly',
              category: 'work',
            ),
          ],
          expenses: [
            expenseRow(date: isoDate(DateTime(now.year, now.month, 1, 8))),
          ],
        ),
      );
      await app.launch(tester);
      await openTab(tester, '分析');

      expect(find.text('3,200'), findsOneWidget);
      expect(find.text('¥2,000'), findsOneWidget);
      expect(find.text('¥12,000'), findsOneWidget);
      expect(find.text('92.3%'), findsOneWidget);

      await tapAndSettle(tester, find.text('支出分析'));
      expect(find.text('食費'), findsOneWidget);
      expect(find.text('100.0%'), findsOneWidget);
    });
  });

  group('一覧の絞り込み', () {
    testWidgets('検索した言葉と、選んだ状態で一覧が変わる', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          subscriptions: [
            subscriptionRow(),
            subscriptionRow(id: 'sub-2', name: 'GitHub', category: 'work'),
            subscriptionRow(id: 'sub-3', name: 'Hulu', status: 'cancelled'),
          ],
        ),
      );
      await app.launch(tester);
      await openTab(tester, 'サブスク');
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.text('GitHub'), findsOneWidget);
      expect(find.text('Hulu'), findsNothing);

      await tester.enterText(find.byType(TextField), 'git');
      await settle(tester);
      expect(find.text('Netflix'), findsNothing);
      expect(find.text('GitHub'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '');
      await tapAndSettle(tester, find.text('解約済み').first);
      expect(find.text('Hulu'), findsOneWidget);
      expect(find.text('GitHub'), findsNothing);
    });

    testWidgets('カレンダーは選んだ日の予定を出し、今日のボタンで戻る', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          expenses: [
            expenseRow(date: isoDate(today.add(const Duration(hours: 9)))),
            expenseRow(
              id: 'exp-2',
              description: '前日の夕食',
              date: isoDate(today.subtract(const Duration(hours: 5))),
            ),
          ],
        ),
      );
      await app.launch(tester);
      await openTab(tester, 'カレンダー');
      expect(find.text('ランチ'), findsOneWidget);

      await tapAndSettle(tester, find.text('${now.day - 1}'));
      expect(find.text('前日の夕食'), findsOneWidget);
      expect(find.text('ランチ'), findsNothing);

      await tapAndSettle(tester, find.byIcon(Icons.today));
      expect(find.text('ランチ'), findsOneWidget);
      expect(find.text('前日の夕食'), findsNothing);
    });
  });

  group('予算の設定', () {
    testWidgets('金額を変えると端末に保存され、ホームの判定に反映される', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          expenses: [
            expenseRow(
              amount: 6000,
              date: isoDate(DateTime(now.year, now.month, 1, 8)),
            ),
          ],
        ),
      );
      await app.launch(tester);
      expect(find.text('順調'), findsOneWidget);

      await tapAndSettle(tester, find.byIcon(Icons.settings_outlined));
      expect(find.text('予算設定'), findsOneWidget);
      expect(find.text('予算の80%で警告'), findsOneWidget);

      await tapAndSettle(tester, find.text('予算を変更'));
      await tester.enterText(find.byType(TextFormField), '');
      await tapAndSettle(tester, find.text('保存'));
      expect(find.text('有効な金額を入力してください'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '5000');
      await tapAndSettle(tester, find.text('保存'));
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getDouble('monthly_budget'), 5000.0);

      await tapAndSettle(tester, find.byType(Switch));
      expect(preferences.getBool('budget_notification_enabled'), isFalse);

      await tapAndSettle(tester, find.byIcon(Icons.arrow_back_ios));
      expect(find.text('予算超過'), findsOneWidget);
      expect(find.text('/ ¥5,000'), findsOneWidget);
    });

    testWidgets('組み替え前に保存した設定を読み込む', (tester) async {
      SharedPreferences.setMockInitialValues({
        'monthly_budget': 50000.0,
        'budget_notification_enabled': false,
        'budget_warning_threshold': 0.6,
      });
      await app.launch(tester);
      expect(find.text('/ ¥50,000'), findsOneWidget);

      await tapAndSettle(tester, find.byIcon(Icons.settings_outlined));
      // 保存した割合は、画面が一度描き直されるまで出ない。
      expect(find.text('予算の80%で警告'), findsOneWidget);
      await tapAndSettle(tester, find.text('予算を変更'));
      expect(find.text('予算の60%で警告'), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    });

    testWidgets('よく使う金額と警告の割合は、選ぶとすぐ保存される', (tester) async {
      await app.launch(tester);
      await tapAndSettle(tester, find.byIcon(Icons.settings_outlined));
      final preferences = await SharedPreferences.getInstance();

      await tapAndSettle(tester, find.text('節約志向'));
      expect(preferences.getDouble('monthly_budget'), 50000.0);

      // 左端まで動かすと、下限の 50% になる。
      await tester.drag(find.byType(Slider), const Offset(-500, 0));
      await settle(tester);
      expect(preferences.getDouble('budget_warning_threshold'), 0.5);
      expect(find.text('予算の50%で警告'), findsOneWidget);
    });
  });
}

Future<List<Map<String, Object?>>> _rows(
  WidgetTester tester,
  TestApp app,
  String table,
) async {
  return (await tester.runAsync(() => app.database.rows(table)))!;
}
