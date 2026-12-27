import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/failing_preferences.dart';
import '../support/japanese_text.dart';
import '../support/legacy_database.dart';
import '../support/test_app.dart';

/// 表示言語の決まり方と、切り替えた直後に画面全体が変わることを確かめる。
void main() {
  late TestApp app;

  setUp(() async {
    app = await TestApp.prepare();
  });

  tearDown(() => app.dispose());

  const englishTabs = ['Home', 'Subs', 'Calendar', 'Expenses', 'Analytics'];

  Future<void> createData(WidgetTester tester) => tester.runAsync(
    () => app.database.create(
      subscriptions: [
        subscriptionRow(startDate: '2025-01-20T00:00:00.000'),
        subscriptionRow(id: 'sub-2', name: 'Gym', billingCycle: 'yearly'),
      ],
      expenses: [
        expenseRow(description: 'Lunch', date: '2025-06-18T09:00:00.000'),
        expenseRow(
          id: 'exp-2',
          description: 'Books',
          date: '2025-05-10T09:00:00.000',
        ),
      ],
    ),
  );

  Future<void> chooseLanguage(
    WidgetTester tester,
    String language, {
    required String settings,
  }) async {
    await tapAndSettle(tester, find.byTooltip(settings));
    await tapAndSettle(tester, find.text(language));
  }

  group('端末の設定に従うとき', () {
    for (final (name, locales, home) in [
      ('日本語', const [Locale('ja', 'JP')], 'ホーム'),
      ('英語', const [Locale('en', 'US')], 'Home'),
      ('イギリス英語', const [Locale('en', 'GB')], 'Home'),
      ('対応していない言語だけ', const [Locale('fr', 'FR')], 'Home'),
      ('フランス語の次が日本語', const [Locale('fr', 'FR'), Locale('ja', 'JP')], 'ホーム'),
    ]) {
      testWidgets('端末が$nameなら、「$home」と出る', (tester) async {
        await app.launch(tester, deviceLocales: locales);
        expect(find.text(home), findsOneWidget);
      });
    }

    testWidgets('起動中に端末の言語が変わると、画面も変わる', (tester) async {
      await app.launch(tester);
      tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
      await settle(tester);
      expect(find.text('Home'), findsOneWidget);
      expect(japaneseOnScreen(tester), isEmpty);
    });
  });

  testWidgets('選んだ言語は、次に開いたときの最初の描画から使う', (tester) async {
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    await app.launch(tester, settles: false);
    expect(find.text('Home'), findsOneWidget);
    expect(japaneseOnScreen(tester), isEmpty);
    await settle(tester);
  });

  testWidgets('英語に切り替えると、開いていたタブも含めてすぐに変わり、日本語にも戻せる', (tester) async {
    await createData(tester);
    await app.launch(tester);
    for (final tab in ['サブスク', 'カレンダー', '家計簿', '分析', 'ホーム']) {
      await openTab(tester, tab);
    }

    await chooseLanguage(tester, 'English', settings: '設定');
    expect(find.text('Settings'), findsOneWidget);
    expect(japaneseOnScreen(tester), {'日本語'});

    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.text('June'), findsOneWidget);
    for (final tab in englishTabs) {
      await openTab(tester, tab);
      expect(japaneseOnScreen(tester), isEmpty, reason: tab);
    }

    await openTab(tester, 'Home');
    await chooseLanguage(tester, '日本語', settings: 'Settings');
    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.text('6月'), findsOneWidget);
    await openTab(tester, 'カレンダー');
    expect(find.text('2025年6月'), findsOneWidget);
    expect(find.text('6月18日(水)の予定'), findsOneWidget);
  });

  testWidgets('英語の端末でも日本語を選べて、「端末の設定に従う」に戻せる', (tester) async {
    await app.launch(tester, deviceLocales: const [Locale('en', 'US')]);
    await chooseLanguage(tester, '日本語', settings: 'Settings');
    expect(find.text('設定'), findsOneWidget);

    await tapAndSettle(tester, find.text('端末の設定に従う'));
    expect(find.text('Settings'), findsOneWidget);
    expect(japaneseOnScreen(tester), {'日本語'});
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('app_language'), 'system');
  });

  testWidgets('日本語を選んであれば、英語の端末で開き直しても日本語', (tester) async {
    SharedPreferences.setMockInitialValues({'app_language': 'ja'});
    await app.launch(tester, deviceLocales: const [Locale('en', 'US')]);
    expect(find.text('ホーム'), findsOneWidget);
  });

  testWidgets('英語でも、端末が 24 時間表示なら午前・午後を付けない', (tester) async {
    tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
    addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
    await createData(tester);
    await app.launch(tester, deviceLocales: const [Locale('en', 'US')]);
    await openTab(tester, 'Expenses');
    await tapAndSettle(tester, find.text('Lunch'));
    expect(find.text('Jun 18, 2025 09:00'), findsOneWidget);

    await tapAndSettle(tester, find.text('Edit'));
    expect(find.text('Jun 18, 2025 09:00'), findsOneWidget);
  });

  testWidgets('前の言語で出した知らせは、切り替えると消える', (tester) async {
    await app.launch(tester);
    await tapAndSettle(tester, find.byTooltip('設定'));
    await tapAndSettle(tester, find.text('予算を変更'));
    await tapAndSettle(tester, find.text('保存'));
    expect(find.text('予算を更新しました'), findsOneWidget);

    await tester.ensureVisible(find.text('English'));
    await tapAndSettle(tester, find.text('English'));
    expect(japaneseOnScreen(tester), {'日本語'});
  });

  testWidgets('選んだ言語が読み上げでも分かる', (tester) async {
    await app.launch(tester);
    await chooseLanguage(tester, 'English', settings: '設定');

    Matcher choice({required bool isSelected}) => isSemantics(
      isButton: true,
      hasSelectedState: true,
      isSelected: isSelected,
    );
    expect(tester.getSemantics(find.text('English')), choice(isSelected: true));
    expect(tester.getSemantics(find.text('日本語')), choice(isSelected: false));
  });

  testWidgets('言語を保存できなければ、元の言語のまま知らせ、直ればやり直せる', (tester) async {
    final store = FailingPreferences.install()..isFailing = false;
    await app.launch(tester);
    await tapAndSettle(tester, find.byTooltip('設定'));
    store.isRejecting = true;
    await tapAndSettle(tester, find.text('English'));
    expect(find.text('言語を変更できませんでした。もう一度お試しください'), findsOneWidget);
    expect(find.text('設定'), findsOneWidget);

    store.isRejecting = false;
    await tapAndSettle(tester, find.text('English'));
    expect(find.text('Settings'), findsOneWidget);
    expect(japaneseOnScreen(tester), {'日本語'});
  });

  group('英語で使うと、日本語が残らない', () {
    Future<void> launchInEnglish(WidgetTester tester) =>
        app.launch(tester, deviceLocales: const [Locale('en', 'US')]);

    void expectNoJapanese(WidgetTester tester) =>
        expect(japaneseOnScreen(tester), isEmpty);

    testWidgets('データが無いときの全タブ', (tester) async {
      await launchInEnglish(tester);
      for (final tab in englishTabs) {
        await openTab(tester, tab);
        expect(japaneseOnScreen(tester), isEmpty, reason: tab);
      }
    });

    testWidgets('サブスクの入力エラー・日付の選択・保存・削除', (tester) async {
      await launchInEnglish(tester);
      await openTab(tester, 'Subs');
      await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
      await tapAndSettle(tester, find.text('Custom'));
      await tapAndSettle(tester, find.text('Add'));
      expect(find.text('Enter a service name'), findsOneWidget);
      expect(find.text('Enter a price'), findsOneWidget);
      expect(find.text('Enter the number of days'), findsOneWidget);
      expectNoJapanese(tester);

      await tapAndSettle(tester, find.text('Jun 18, 2025'));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(find.text('June 2025'), findsOneWidget);
      expectNoJapanese(tester);
      await tapAndSettle(tester, find.text('OK'));

      await tester.enterText(find.byType(TextFormField).at(0), 'Music');
      await tester.enterText(find.byType(TextFormField).at(1), '980');
      await tester.enterText(find.byType(TextFormField).at(2), '14');
      await tapAndSettle(tester, find.text('Add'));
      expect(find.text('Subscription added'), findsOneWidget);
      expect(find.text('¥980 / cycle'), findsOneWidget);
      expectNoJapanese(tester);
      await waitForSnackBarToClose(tester);

      await tapAndSettle(tester, find.text('Music'));
      expect(find.text('Edit subscription'), findsOneWidget);
      expectNoJapanese(tester);
      await tapAndSettle(tester, find.byIcon(Icons.delete_outline_rounded));
      expect(find.textContaining('Delete Music?'), findsOneWidget);
      expectNoJapanese(tester);
      await tapAndSettle(tester, find.text('Delete').last);
      expect(find.text('Subscription deleted'), findsOneWidget);
      expectNoJapanese(tester);
    });

    testWidgets('支出の入力エラー・日時の選択・詳細・削除', (tester) async {
      await launchInEnglish(tester);
      await openTab(tester, 'Expenses');
      await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
      await tapAndSettle(tester, find.text('Add'));
      expect(find.text('Enter an amount'), findsOneWidget);
      expect(find.text('Enter a description'), findsOneWidget);
      expectNoJapanese(tester);

      await tapAndSettle(tester, find.textContaining('Jun 18, 2025'));
      expectNoJapanese(tester);
      await tapAndSettle(tester, find.text('OK'));
      expect(find.byType(TimePickerDialog), findsOneWidget);
      expectNoJapanese(tester);
      await tapAndSettle(tester, find.text('OK'));

      await tester.enterText(find.byType(TextFormField).at(0), '500');
      await tester.enterText(find.byType(TextFormField).at(1), 'Coffee');
      await tapAndSettle(tester, find.text('Add'));
      expect(find.text('Expense added'), findsOneWidget);
      await waitForSnackBarToClose(tester);

      await tapAndSettle(tester, find.text('Coffee'));
      expect(find.text('Edit'), findsOneWidget);
      expectNoJapanese(tester);
      await tapAndSettle(tester, find.text('Delete'));
      expectNoJapanese(tester);
      await tapAndSettle(tester, find.text('Delete').last);
      expect(find.text('Expense deleted'), findsOneWidget);
      expectNoJapanese(tester);
    });

    testWidgets('カレンダーの予定の詳細・追加のシート・検索', (tester) async {
      await createData(tester);
      await launchInEnglish(tester);
      await tapAndSettle(tester, find.byTooltip('Add'));
      expect(find.text('Add new'), findsOneWidget);
      expectNoJapanese(tester);
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);

      await openTab(tester, 'Calendar');
      expect(find.text('Wed, Jun 18'), findsOneWidget);
      await tapAndSettle(tester, find.text('Lunch'));
      expect(find.text('Manual expense'), findsOneWidget);
      expectNoJapanese(tester);
      await tapAndSettle(tester, find.text('Close'));

      await openTab(tester, 'Subs');
      await tapAndSettle(tester, find.byTooltip('Search'));
      expectNoJapanese(tester);
      await tester.enterText(find.byType(TextField), 'entertainment');
      await settle(tester);
      expect(find.text('Netflix'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'zzz');
      await settle(tester);
      expect(find.text('No results found'), findsOneWidget);
      expectNoJapanese(tester);
    });

    testWidgets('読み込みに失敗したとき', (tester) async {
      await createData(tester);
      await tester.runAsync(
        () => app.database.execute(
          'ALTER TABLE expense_entries RENAME TO hidden_expenses',
        ),
      );
      await launchInEnglish(tester);
      expect(find.text("Couldn't load your records"), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expectNoJapanese(tester);
    });
  });
}
