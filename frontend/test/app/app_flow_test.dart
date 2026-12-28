import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/legacy_database.dart';
import '../support/test_app.dart';

/// 画面の操作から保存されるデータまでを通しで確かめる。
/// 見た目を変えても、保存されるデータと計算の期待値は変えない。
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
      // 保存されている次回請求日（2/15）は過ぎているので、今日から数え直す。
      expect(find.text('次は 7月15日'), findsOneWidget);
      expect(find.text('1,490円 / 月'), findsOneWidget);

      await tapAndSettle(tester, find.text('Netflix'));
      expect(find.text('サブスク編集'), findsOneWidget);
      expect(find.text('家族プラン'), findsOneWidget);
      expect(find.text('2025年1月15日'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(1), '1980');
      await tapAndSettle(tester, find.text('更新する'));
      expect(find.text('サブスクリプションを更新しました'), findsOneWidget);
      expect(find.text('1,980円 / 月'), findsOneWidget);

      final updated = await app.rows(tester, 'subscriptions');
      expect(updated.single['price'], 1980.0);
      expect(updated.single['startDate'], '2025-01-15T10:20:30.123456');
      expect(updated.single['createdAt'], '2025-01-15T10:20:30.123456');
      expect(updated.single['updatedAt'], startsWith('2025-06-18T10:00'));

      await tapAndSettle(tester, find.text('Netflix'));
      await tapAndSettle(tester, find.byIcon(Icons.delete_outline_rounded));
      expect(find.text('Netflix を削除しますか？\nこの操作は取り消せません。'), findsOneWidget);
      await tapAndSettle(tester, find.text('削除'));

      expect(find.text('サブスクリプションがありません'), findsOneWidget);
      expect(await app.rows(tester, 'subscriptions'), isEmpty);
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
      expect(find.text('1,200円'), findsNWidgets(2));

      await tapAndSettle(tester, find.text('ランチ'));
      await tapAndSettle(tester, find.text('編集'));
      expect(find.text('支出編集'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '1500');
      await tapAndSettle(tester, find.text('更新する'));
      expect(find.text('支出を更新しました'), findsOneWidget);

      final updated = await app.rows(tester, 'expense_entries');
      expect(updated.single['amount'], 1500.0);
      expect(updated.single['isSubscription'], 0);
      expect(updated.single['createdAt'], '2025-01-20T12:00:00.000');

      await tapAndSettle(tester, find.text('ランチ'));
      await tapAndSettle(tester, find.text('削除'));
      expect(find.text('ランチ を削除しますか？'), findsOneWidget);
      await tapAndSettle(tester, find.text('削除').last);

      expect(find.text('支出を削除しました'), findsOneWidget);
      expect(find.text('支出データがありません'), findsOneWidget);
      expect(await app.rows(tester, 'expense_entries'), isEmpty);
    });
  });

  group('サブスクの追加', () {
    Future<void> openForm(WidgetTester tester) async {
      await app.launch(tester);
      await openTab(tester, 'サブスク');
      await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
      expect(find.text('サブスク追加'), findsOneWidget);
    }

    testWidgets('今日から始まる月額は、初回の今日が次の請求日になる', (tester) async {
      await openForm(tester);
      await tester.enterText(find.byType(TextFormField).at(0), ' Spotify ');
      await tester.enterText(find.byType(TextFormField).at(1), '980');
      await tapAndSettle(tester, find.text('追加する'));

      expect(find.text('サブスクリプションを追加しました'), findsOneWidget);
      final row = (await app.rows(tester, 'subscriptions')).single;
      expect(row['name'], 'Spotify');
      expect(row['price'], 980.0);
      expect(row['currency'], 'JPY');
      expect(row['billingCycle'], 'monthly');
      expect(row['customCycleDays'], isNull);
      expect(row['category'], 'entertainment');
      expect(row['status'], 'active');
      expect(row['memo'], isNull);
      expect(row['id'], hasLength(36));
      expect(row['nextBillingDate'], isoDate(today));
      expect(find.text('次は 6月18日'), findsOneWidget);
    });

    testWidgets('年額を選ぶと、年額として保存する', (tester) async {
      await openForm(tester);
      await tester.enterText(find.byType(TextFormField).at(0), 'Prime');
      await tester.enterText(find.byType(TextFormField).at(1), '5900');
      await tapAndSettle(tester, find.text('年額'));
      await tapAndSettle(tester, find.text('追加する'));

      final row = (await app.rows(tester, 'subscriptions')).single;
      expect(row['billingCycle'], 'yearly');
    });

    testWidgets('カスタム周期は、日数を入れるまで保存しない', (tester) async {
      await openForm(tester);
      await tester.enterText(find.byType(TextFormField).at(0), 'コンタクト');
      await tester.enterText(find.byType(TextFormField).at(1), '3000');
      await tapAndSettle(tester, find.text('カスタム'));
      await tapAndSettle(tester, find.text('追加する'));
      expect(find.text('周期の日数を入力してください'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(2), '14');
      await tapAndSettle(tester, find.text('追加する'));

      final row = (await app.rows(tester, 'subscriptions')).single;
      expect(row['customCycleDays'], 14);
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
      expect(find.text('料金は1,000,000円以下で入力してください'), findsOneWidget);

      expect(await app.rows(tester, 'subscriptions'), isEmpty);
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

      expect(find.text('サブスクリプションを保存できませんでした。もう一度お試しください'), findsOneWidget);
      expect(find.text('サブスク追加'), findsOneWidget);
      expect(find.text('Spotify'), findsOneWidget);

      await tester.runAsync(
        () => app.database.execute(
          'ALTER TABLE hidden_subscriptions RENAME TO subscriptions',
        ),
      );
      await waitForSnackBarToClose(tester);
      await tapAndSettle(tester, find.text('追加する'));
      expect(await app.rows(tester, 'subscriptions'), hasLength(1));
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
      expect(find.text('97,600円'), findsOneWidget);
      expect(find.text('100,000円中 2%'), findsOneWidget);
      expect(find.text('ディナー'), findsOneWidget);

      final row = (await app.rows(tester, 'expense_entries')).single;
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
      expect(find.text('金額は10,000,000円以下で入力してください'), findsOneWidget);
      expect(await app.rows(tester, 'expense_entries'), isEmpty);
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
      expect(find.text('記録を読み込めませんでした'), findsOneWidget);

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
      expect(find.text('記録を読み込めませんでした'), findsOneWidget);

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
              startDate: isoDate(DateTime(now.year - 1, now.month, 21)),
            ),
            subscriptionRow(
              id: 'sub-3',
              name: 'Weekly',
              price: 700,
              billingCycle: 'custom',
              customCycleDays: 7,
              startDate: isoDate(today.subtract(const Duration(days: 14))),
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
      expect(find.text('15,500円'), findsOneWidget);
      expect(find.text('4,500円'), findsOneWidget);
      expect(find.text('100,000円中 85%'), findsOneWidget);
      expect(find.text('注意・予算まで あと'), findsOneWidget);
      expect(find.text('Prime'), findsOneWidget);
      expect(find.text('エンタメ・あと3日'), findsOneWidget);
      expect(find.text('エンタメ・今日'), findsOneWidget);
      expect(find.text('2件'), findsOneWidget);
    });

    testWidgets('前月末日の支出は、前月だけに数える', (tester) async {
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
      expect(find.text('300円'), findsNothing);

      await tapAndSettle(tester, find.byIcon(Icons.chevron_left_rounded));
      expect(find.text('350円'), findsOneWidget);
    });

    testWidgets('カレンダーは契約開始日と同じ日に支払いを出し、開始前には出さない', (tester) async {
      final start = DateTime(now.year - 1, now.month, now.day);
      await tester.runAsync(
        () => app.database.create(
          subscriptions: [
            subscriptionRow(startDate: isoDate(start)),
            subscriptionRow(
              id: 'sub-2',
              name: '来年から',
              startDate: isoDate(DateTime(now.year + 1, now.month, now.day)),
            ),
          ],
        ),
      );
      await app.launch(tester);
      await openTab(tester, 'カレンダー');

      expect(
        find.text('${DateFormat('M月d日(E)', 'ja').format(now)}の予定'),
        findsOneWidget,
      );
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.text('来年から'), findsNothing);
      expect(find.text('6月の支払い・1件'), findsOneWidget);
    });

    testWidgets('分析は月額換算をカテゴリごとに合計し、支出にも切り替えられる', (tester) async {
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

      expect(find.text('3,200円'), findsOneWidget);
      expect(find.text('2,000円'), findsOneWidget);
      expect(find.text('12,000円'), findsNothing);
      expect(find.text('1,000円'), findsNWidgets(2));
      expect(find.text('50%'), findsNWidgets(2));

      await tapAndSettle(tester, find.text('今月の支出'));
      expect(find.text('食費'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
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

      await tapAndSettle(tester, find.byIcon(Icons.search_rounded).first);
      await tester.enterText(find.byType(TextField), 'git');
      await settle(tester);
      expect(find.text('Netflix'), findsNothing);
      expect(find.text('GitHub'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '');
      await tapAndSettle(tester, find.text('解約済み 1'));
      expect(find.text('Hulu'), findsOneWidget);
      expect(find.text('GitHub'), findsNothing);
    });

    testWidgets('解約済みのサブスクには、次の支払日を出さない', (tester) async {
      await tester.runAsync(
        () => app.database.create(
          subscriptions: [
            subscriptionRow(),
            subscriptionRow(id: 'sub-2', name: 'Hulu', status: 'cancelled'),
          ],
        ),
      );
      await app.launch(tester);
      await openTab(tester, 'サブスク');
      expect(find.textContaining('次は'), findsOneWidget);

      await tapAndSettle(tester, find.text('解約済み 1'));
      expect(find.text('Hulu'), findsOneWidget);
      expect(find.textContaining('次は'), findsNothing);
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

      await tapAndSettle(tester, find.byIcon(Icons.today_rounded));
      expect(find.text('ランチ'), findsOneWidget);
      expect(find.text('前日の夕食'), findsNothing);
    });
  });

  testWidgets('裏にいる間に月をまたぐと、戻ったときに新しい月と日数になる', (tester) async {
    await tester.runAsync(
      () => app.database.create(
        subscriptions: [subscriptionRow(startDate: '2025-01-25T00:00:00.000')],
      ),
    );
    await app.launch(tester);
    expect(find.text('6月'), findsOneWidget);
    expect(find.textContaining('あと7日'), findsOneWidget);

    leaveAndReturn(
      tester,
      whileAway: () => app.elapsed = const Duration(days: 33),
    );
    await settle(tester);

    expect(find.text('7月'), findsOneWidget);
    expect(find.textContaining('あと4日'), findsOneWidget);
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
      expect(find.text('予算まで あと'), findsOneWidget);

      await tapAndSettle(tester, find.byIcon(Icons.tune_rounded));
      expect(find.text('設定'), findsOneWidget);
      expect(find.text('予算の80%で警告'), findsOneWidget);

      await tapAndSettle(tester, find.text('予算を変更'));
      await tester.enterText(find.byType(TextFormField), '');
      await tapAndSettle(tester, find.text('保存'));
      expect(find.text('有効な金額を入力してください'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '5000');
      await tapAndSettle(tester, find.text('保存'));
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getDouble('monthly_budget'), 5000.0);

      await tapAndSettle(tester, find.byType(BackButton));
      expect(find.text('予算を超えた額'), findsOneWidget);
      expect(find.text('5,000円中 100%'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
    });

    testWidgets('組み替え前に保存した設定を読み込む', (tester) async {
      SharedPreferences.setMockInitialValues({
        'monthly_budget': 50000.0,
        'budget_notification_enabled': false,
        'budget_warning_threshold': 0.6,
      });
      await app.launch(tester);
      expect(find.text('50,000円中 0%'), findsOneWidget);

      await tapAndSettle(tester, find.byIcon(Icons.tune_rounded));
      expect(find.text('予算の60%で警告'), findsOneWidget);
      expect(find.byType(Switch), findsNothing);

      await tapAndSettle(tester, find.text('節約志向'));
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getBool('budget_notification_enabled'), isFalse);
    });

    testWidgets('よく使う金額と警告の割合は、選ぶとすぐ保存される', (tester) async {
      await app.launch(tester);
      await tapAndSettle(tester, find.byIcon(Icons.tune_rounded));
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
