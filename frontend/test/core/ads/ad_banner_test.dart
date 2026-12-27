import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/ads/ad_banner.dart';
import 'package:subslife/core/ads/ads_gate.dart';
import 'package:subslife/core/time/clock.dart';

import '../../support/fake_ad_platform.dart';
import '../../support/fake_ads.dart';
import '../../support/test_app.dart';

void main() {
  const minute = Duration(minutes: 1);
  const second = Duration(seconds: 1);

  late FakeAdPlatform platform;
  late FakeAds ads;
  late AdsGate gate;
  late Duration clockShift;

  Future<void> pumpBanner(WidgetTester tester) async {
    platform = FakeAdPlatform(tester);
    ads = FakeAds(adUnitId: 'chosen-banner-id');
    gate = AdsGate(
      ads: ads.service,
      consent: ads.consent,
      tracking: ads.tracking,
    );
    clockShift = Duration.zero;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<Clock>.value(
            value: () => tester.binding.clock.now().add(clockShift),
          ),
          ChangeNotifierProvider.value(value: gate),
        ],
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: AdBanner(),
        ),
      ),
    );
  }

  Future<void> startLoading(WidgetTester tester) async {
    await pumpBanner(tester);
    await gate.prepare(canInterrupt: () => true);
    await tester.pump();
    expect(platform.loads, hasLength(1));
  }

  /// [delay] の直前までは読み込まず、ちょうどで読み込むこと。
  Future<void> expectLoadAfter(WidgetTester tester, Duration delay) async {
    final before = platform.loads.length;
    await tester.pump(delay - second);
    expect(platform.loads, hasLength(before));
    await tester.pump(second);
    expect(platform.loads, hasLength(before + 1));
  }

  testWidgets('確認が済むまで広告を読み込まず、済んだら 1 回だけ読み込む', (tester) async {
    await pumpBanner(tester);
    await tester.pump(const Duration(seconds: 30));
    expect(platform.loads, isEmpty);

    await gate.prepare(canInterrupt: () => true);
    await tester.pump();
    expect(platform.loads.single.adUnitId, 'chosen-banner-id');

    await gate.showPrivacyOptions();
    await tester.pump();

    expect(platform.loads, hasLength(1));
  });

  testWidgets('広告の開始を待つ間は読み込まず、始まったら読み込む', (tester) async {
    await pumpBanner(tester);
    ads.starting = Completer();
    final preparing = gate.prepare(canInterrupt: () => true);
    await tester.pump();
    await tester.pump();
    expect(platform.loads, isEmpty);

    ads.starting!.complete();
    await preparing;
    await tester.pump();

    expect(platform.loads.single.adUnitId, 'chosen-banner-id');
  });

  testWidgets('同意が得られなければ広告を読み込まない', (tester) async {
    await pumpBanner(tester);
    ads.canRequestAds = false;

    await gate.prepare(canInterrupt: () => true);
    await tester.pump();

    expect(platform.loads, isEmpty);
  });

  final onIos = TargetPlatformVariant.only(TargetPlatform.iOS);

  for (final (name, isLoaded) in [('出ている', true), ('読み込み中の', false)]) {
    testWidgets('$name広告の枠が消えたら、広告を破棄する', (tester) async {
      await startLoading(tester);
      if (isLoaded) await platform.succeed();

      ads.canRequestAds = false;
      await gate.showPrivacyOptions();
      await tester.pump();

      expect(platform.disposedAdIds, [platform.loads.single.adId]);
    }, variant: onIos);
  }

  group('読み込みのやり直し', () {
    testWidgets('失敗しても、1 分後に読み込み直して広告を出す', (tester) async {
      await startLoading(tester);
      await platform.fail();
      expect(find.byType(AdWidget), findsNothing);

      await expectLoadAfter(tester, minute);
      await platform.succeed();

      expect(find.byType(AdWidget), findsOneWidget);
      expect(platform.disposedAdIds, [platform.loads.first.adId]);
    }, variant: onIos);

    testWidgets('続けて失敗すると間隔を広げ、8 分より長くはしない', (tester) async {
      await startLoading(tester);
      for (final minutes in [1, 2, 4, 8, 8]) {
        await platform.fail();
        await expectLoadAfter(tester, minute * minutes);
      }
    });

    testWidgets('読み込みの結果を待つ間は、次を読み込まない', (tester) async {
      await startLoading(tester);

      await tester.pump(minute * 30);
      leaveAndReturn(tester, whileAway: () {});
      await tester.pump(minute * 30);

      expect(platform.loads, hasLength(1));
    });

    testWidgets('広告が出ている間は、時間がたっても、戻ってきても読み込まない', (tester) async {
      await startLoading(tester);
      await platform.succeed();

      await tester.pump(minute * 30);
      leaveAndReturn(tester, whileAway: () {});
      await tester.pump(minute * 30);

      expect(platform.loads, hasLength(1));
    }, variant: onIos);

    testWidgets('出ている広告の自動更新が失敗しても、今の広告を残す', (tester) async {
      await startLoading(tester);
      await platform.succeed();

      await platform.fail();
      await tester.pump(minute * 30);

      expect(find.byType(AdWidget), findsOneWidget);
      expect(platform.disposedAdIds, isEmpty);
      expect(platform.loads, hasLength(1));
    }, variant: onIos);

    testWidgets('裏にある間は読み込まず、前の失敗から 1 分たって戻ればすぐ読み込む', (tester) async {
      await startLoading(tester);
      await platform.fail();
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump(minute * 30);
      expect(platform.loads, hasLength(1));

      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect(platform.loads, hasLength(2));
    });

    testWidgets('すぐ戻ってきたときは、前の失敗から 1 分たつまで待つ', (tester) async {
      await startLoading(tester);
      await platform.fail();
      await tester.pump(second * 20);

      leaveAndReturn(tester, whileAway: () {});

      await expectLoadAfter(tester, second * 40);
    });

    testWidgets('間隔が広がったあとに戻ってきたら、1 分の間隔からやり直す', (tester) async {
      await startLoading(tester);
      for (final minutes in [1, 2, 4]) {
        await platform.fail();
        await tester.pump(minute * minutes);
      }
      await platform.fail();
      await tester.pump(minute);
      expect(platform.loads, hasLength(4));

      leaveAndReturn(tester, whileAway: () {});
      await tester.pump();
      expect(platform.loads, hasLength(5));

      await platform.fail();
      await expectLoadAfter(tester, minute);
    });

    testWidgets('読み込みの結果を待つ間に戻ってきても、1 分の間隔に戻す', (tester) async {
      await startLoading(tester);
      for (final minutes in [1, 2, 4]) {
        await platform.fail();
        await tester.pump(minute * minutes);
      }

      leaveAndReturn(tester, whileAway: () {});
      await platform.fail();

      await expectLoadAfter(tester, minute);
    });

    testWidgets('端末の時計が戻されても、1 分より長くは待たない', (tester) async {
      await startLoading(tester);
      await platform.fail();

      leaveAndReturn(
        tester,
        whileAway: () => clockShift = const Duration(days: -1),
      );

      await expectLoadAfter(tester, minute);
    });

    testWidgets('コントロールセンターなどが重なっている間は、読み込まない', (tester) async {
      await startLoading(tester);
      await platform.fail();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);

      await tester.pump(minute * 30);

      expect(platform.loads, hasLength(1));
    });

    testWidgets('裏にある間に失敗したら、戻ってからやり直す', (tester) async {
      await startLoading(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await platform.fail();
      await tester.pump(minute * 5);
      expect(platform.loads, hasLength(1));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(platform.loads, hasLength(2));
    });

    testWidgets('裏にある間に広告を出せるようになったら、戻ってから読み込む', (tester) async {
      await pumpBanner(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await gate.prepare(canInterrupt: () => true);
      await tester.pump(minute);
      expect(platform.loads, isEmpty);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(platform.loads, hasLength(1));
    });

    testWidgets('やり直しを待つ間に広告の枠が消えたら、もう読み込まない', (tester) async {
      await startLoading(tester);
      await platform.fail();
      ads.canRequestAds = false;
      await gate.showPrivacyOptions();
      await tester.pump();

      await tester.pump(minute * 30);
      leaveAndReturn(tester, whileAway: () {});
      await tester.pump(minute * 30);

      expect(platform.loads, hasLength(1));
      expect(platform.disposedAdIds, [platform.loads.single.adId]);
    });
  });
}
