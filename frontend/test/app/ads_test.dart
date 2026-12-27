import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/ads/ad_banner.dart';

import '../support/fake_ads.dart';
import '../support/legacy_database.dart';
import '../support/test_app.dart';

/// 広告の確認を始めるタイミングと、設定に出す入口を、アプリ全体で確かめる。
void main() {
  late TestApp app;
  late FakeAds ads;

  setUp(() async {
    app = await TestApp.prepare();
    ads = FakeAds()
      ..requiresConsent = true
      ..canRequestAds = false
      ..needsTrackingAnswer = true;
  });

  tearDown(() => app.dispose());

  const allSteps = ['同意の更新', '同意の画面', '追跡の確認', '広告の開始'];

  Future<void> createExpense(WidgetTester tester) => tester.runAsync(
    () => app.database.create(
      subscriptions: [],
      expenses: [expenseRow(date: '2025-06-18T09:00:00.000')],
    ),
  );

  testWidgets('記録が無い間は何も聞かず、1 件目を保存してホームに戻ると始める', (tester) async {
    await app.launch(tester, ads: ads);
    expect(ads.calls, isEmpty);

    await openTab(tester, '家計簿');
    await tapAndSettle(tester, find.byIcon(Icons.add_rounded));
    await tester.enterText(find.byType(TextFormField).at(0), '800');
    await tester.enterText(find.byType(TextFormField).at(1), 'ランチ');
    await tapAndSettle(tester, find.text('追加する'));
    expect(ads.calls, isEmpty);

    await openTab(tester, 'ホーム');
    expect(ads.calls, allSteps);
  });

  testWidgets('記録があれば、起動してすぐ始める', (tester) async {
    await createExpense(tester);
    await app.launch(tester, ads: ads);

    expect(ads.calls, allSteps);
    expect(find.byType(AdBanner), findsOneWidget);
  });

  testWidgets('サブスクだけを登録した人にも始める', (tester) async {
    await tester.runAsync(
      () => app.database.create(
        subscriptions: [subscriptionRow(startDate: '2025-01-20T00:00:00.000')],
      ),
    );
    await app.launch(tester, ads: ads);

    expect(ads.calls, allSteps);
  });

  testWidgets('同意の画面を読み込む間に設定を開いたら出さず、ホームに戻ると出す', (tester) async {
    await createExpense(tester);
    ads.formLoading = Completer();
    await app.launch(tester, ads: ads);
    await tapAndSettle(tester, find.byTooltip('設定'));
    ads.formLoading!.complete();
    await settle(tester);
    expect(ads.calls, isNot(contains('同意の画面')));

    await tapAndSettle(tester, find.byTooltip('戻る'));
    expect(ads.calls, containsAllInOrder(allSteps));
  });

  testWidgets('裏に回っている間は確認を出さず、戻ったら出す', (tester) async {
    await createExpense(tester);
    ads.formLoading = Completer();
    await app.launch(tester, ads: ads);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    ads.formLoading!.complete();
    await settle(tester);
    expect(ads.calls, isNot(contains('同意の画面')));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(ads.calls, containsAllInOrder(allSteps));
  });

  testWidgets('準備の途中でアプリに戻ってきたら、終わったあとにもう一度試す', (tester) async {
    await createExpense(tester);
    ads
      ..isOffline = true
      ..updating = Completer();
    await app.launch(tester, ads: ads);
    leaveAndReturn(tester, whileAway: () {});
    await settle(tester);
    expect(ads.calls, ['同意の更新']);

    ads.updating!.complete();
    await settle(tester);
    expect(ads.calls, ['同意の更新', '同意の更新']);
  });

  testWidgets('圏外で始められなかったら、アプリに戻ってきたときにやり直す', (tester) async {
    await createExpense(tester);
    ads.isOffline = true;
    await app.launch(tester, ads: ads);
    expect(ads.calls, isNot(contains('広告の開始')));
    expect(tester.takeException(), isNull);

    leaveAndReturn(tester, whileAway: () => ads.isOffline = false);
    await settle(tester);

    expect(ads.calls, containsAllInOrder(allSteps));
  });

  group('設定の「広告のプライバシー設定」', () {
    testWidgets('必要が無い地域では出さない', (tester) async {
      await app.launch(tester, ads: ads);
      await tapAndSettle(tester, find.byTooltip('設定'));

      expect(find.text('広告のプライバシー設定'), findsNothing);
    });

    testWidgets('必要な地域では出し、押すと変更の画面を開く', (tester) async {
      ads.requiresPrivacyOptions = true;
      await app.launch(tester, ads: ads);
      await tapAndSettle(tester, find.byTooltip('設定'));
      await tapAndSettle(tester, find.text('広告のプライバシー設定'));

      expect(ads.calls, ['同意の更新', '同意の変更画面']);
    });

    testWidgets('開くのを待つ間に何度押しても、1 回だけ開く', (tester) async {
      ads
        ..requiresPrivacyOptions = true
        ..privacyOptionsOpen = Completer();
      await app.launch(tester, ads: ads);
      await tapAndSettle(tester, find.byTooltip('設定'));
      await tapAndSettle(tester, find.text('広告のプライバシー設定'));
      await tapAndSettle(tester, find.text('広告のプライバシー設定'));
      expect(ads.calls, ['同意の更新', '同意の変更画面']);

      ads.privacyOptionsOpen!.complete();
      await settle(tester);
      await tapAndSettle(tester, find.text('広告のプライバシー設定'));
      expect(ads.calls.last, '同意の変更画面');
      expect(ads.calls, hasLength(3));
    });

    testWidgets('設定を閉じたあとに開くのが失敗しても、エラーにしない', (tester) async {
      ads
        ..requiresPrivacyOptions = true
        ..failsToShowPrivacyOptions = true
        ..privacyOptionsOpen = Completer();
      await app.launch(tester, ads: ads);
      await tapAndSettle(tester, find.byTooltip('設定'));
      await tapAndSettle(tester, find.text('広告のプライバシー設定'));
      await tapAndSettle(tester, find.byTooltip('戻る'));
      ads.privacyOptionsOpen!.complete();
      await settle(tester);

      expect(tester.takeException(), isNull);
    });

    testWidgets('開けなければ、その場で知らせる', (tester) async {
      ads
        ..requiresPrivacyOptions = true
        ..failsToShowPrivacyOptions = true;
      await app.launch(tester, ads: ads);
      await tapAndSettle(tester, find.byTooltip('設定'));
      await tapAndSettle(tester, find.text('広告のプライバシー設定'));

      expect(find.textContaining('設定を開けませんでした'), findsOneWidget);
    });
  });
}
