import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/ads/ads_gate.dart';

import '../../support/fake_ads.dart';

void main() {
  late FakeAds ads;
  late AdsGate gate;

  setUp(() {
    ads = FakeAds();
    gate = AdsGate(
      ads: ads.service,
      consent: ads.consent,
      tracking: ads.tracking,
    );
  });

  Future<bool> prepare() => gate.prepare(canInterrupt: () => true);

  test('同意 → 追跡 → 広告の順に進む', () async {
    ads
      ..requiresConsent = true
      ..canRequestAds = false
      ..needsTrackingAnswer = true;

    await prepare();

    expect(ads.calls, ['同意の更新', '同意の画面', '追跡の確認', '広告の開始']);
    expect(gate.bannerAdUnitId, 'banner-id');
  });

  test('同意が要らない地域で、追跡も答え済みなら、何も聞かない', () async {
    await prepare();

    expect(ads.calls, ['同意の更新', '広告の開始']);
    expect(gate.showsPrivacyOptions, isFalse);
  });

  test('広告を出さない版では、何も聞かない', () async {
    ads
      ..adUnitId = ''
      ..requiresConsent = true
      ..needsTrackingAnswer = true;

    await prepare();
    await gate.refreshPrivacyOptions();

    expect(ads.calls, isEmpty);
    expect(gate.bannerAdUnitId, isNull);
  });

  test('圏外で同意が分からなければ広告を出さず、次の機会にやり直す', () async {
    ads
      ..isOffline = true
      ..canRequestAds = false
      ..needsTrackingAnswer = true;
    await prepare();
    expect(ads.calls, ['同意の更新']);
    expect(gate.bannerAdUnitId, isNull);

    ads
      ..isOffline = false
      ..canRequestAds = true;
    await prepare();
    expect(ads.calls.skip(1), ['同意の更新', '追跡の確認', '広告の開始']);
    expect(gate.bannerAdUnitId, 'banner-id');
  });

  test('圏外でも、前回の同意が残っていれば広告を出す', () async {
    ads.isOffline = true;

    await prepare();

    expect(gate.bannerAdUnitId, 'banner-id');
  });

  test('同意の画面を読み込む間に入力が始まったら、出さずに次へ回す', () async {
    ads
      ..requiresConsent = true
      ..canRequestAds = false
      ..needsTrackingAnswer = true
      ..formLoading = Completer();
    var isFree = true;
    final preparing = gate.prepare(canInterrupt: () => isFree);
    await pumpEventQueue();
    isFree = false;
    ads.formLoading!.complete();
    await preparing;
    expect(ads.calls, ['同意の更新']);

    await prepare();
    expect(ads.calls.skip(1), ['同意の更新', '同意の画面', '追跡の確認', '広告の開始']);
  });

  test('前回の同意が残っていても、途中で入力が始まったら追跡を聞かない', () async {
    ads
      ..requiresConsent = true
      ..needsTrackingAnswer = true
      ..formLoading = Completer();
    var isFree = true;
    final preparing = gate.prepare(canInterrupt: () => isFree);
    await pumpEventQueue();
    isFree = false;
    ads.formLoading!.complete();
    await preparing;

    expect(ads.calls, ['同意の更新']);
  });

  test('同意の画面を出せず、同意が得られなければ、広告を出さない', () async {
    ads
      ..requiresConsent = true
      ..canRequestAds = false
      ..failsToShowForm = true;

    await prepare();

    expect(ads.calls, ['同意の更新', '同意の画面']);
    expect(gate.bannerAdUnitId, isNull);
  });

  for (final (name, fail) in [
    ('追跡の確認', (FakeAds ads, bool fails) => ads.failsToRequestTracking = fails),
    ('広告の開始', (FakeAds ads, bool fails) => ads.failsToStart = fails),
  ]) {
    test('$nameに失敗しても例外を投げず、次の機会にやり直す', () async {
      ads.needsTrackingAnswer = true;
      fail(ads, true);
      await prepare();
      expect(gate.bannerAdUnitId, isNull);

      fail(ads, false);
      await prepare();
      expect(ads.calls.where((call) => call == name), hasLength(2));
      expect(gate.bannerAdUnitId, 'banner-id');
    });
  }

  test('追跡の確認が出ないまま終わったら、広告を始めずに聞き直す', () async {
    ads
      ..needsTrackingAnswer = true
      ..ignoresTrackingRequest = true;
    await prepare();
    expect(ads.calls, isNot(contains('広告の開始')));
    expect(gate.bannerAdUnitId, isNull);

    ads.ignoresTrackingRequest = false;
    await prepare();
    expect(gate.bannerAdUnitId, 'banner-id');
  });

  test('準備の途中と、済んだあとに呼ばれても、二重に進めない', () async {
    await Future.wait([prepare(), prepare()]);
    await prepare();

    expect(ads.calls, ['同意の更新', '広告の開始']);
  });

  group('時間を空けてやり直せば済むか', () {
    for (final (name, fail) in [
      ('圏外で同意が分からない', (FakeAds ads) => ads.isOffline = true),
      (
        '同意の画面を出せない',
        (FakeAds ads) => ads
          ..requiresConsent = true
          ..failsToShowForm = true,
      ),
    ]) {
      test('$nameまま広告を出せなければ、やり直す', () async {
        ads.canRequestAds = false;
        fail(ads);

        expect(await prepare(), isTrue);
      });
    }

    test('広告の開始に失敗したら、やり直す', () async {
      ads.failsToStart = true;

      expect(await prepare(), isTrue);
    });

    test('圏外でも、前回の同意で広告を出せたら、やり直さない', () async {
      ads.isOffline = true;

      expect(await prepare(), isFalse);
    });

    test('失敗せずに広告を出せないと決まったら、やり直さない', () async {
      ads.canRequestAds = false;

      expect(await prepare(), isFalse);
    });

    test('広告を出さない版では、やり直さない', () async {
      ads
        ..adUnitId = ''
        ..isOffline = true;

      expect(await prepare(), isFalse);
    });
  });

  group('同意をあとから変える入口', () {
    test('準備が始まっていなくても、必要な地域なら出す。確認は出さない', () async {
      ads
        ..requiresConsent = true
        ..requiresPrivacyOptions = true
        ..needsTrackingAnswer = true;
      var notified = 0;
      gate.addListener(() => notified++);

      await gate.refreshPrivacyOptions();

      expect(gate.showsPrivacyOptions, isTrue);
      expect(notified, 1);
      expect(ads.calls, ['同意の更新']);
    });

    test('圏外でも、前回「必要」と分かっていれば出す', () async {
      ads
        ..isOffline = true
        ..requiresPrivacyOptions = true;

      await gate.refreshPrivacyOptions();

      expect(gate.showsPrivacyOptions, isTrue);
    });

    test('準備が途中で止まっても入口は出し、そこで変えても追跡を聞かない', () async {
      ads
        ..requiresConsent = true
        ..requiresPrivacyOptions = true
        ..needsTrackingAnswer = true
        ..formLoading = Completer();
      var isFree = true;
      final preparing = gate.prepare(canInterrupt: () => isFree);
      await pumpEventQueue();
      isFree = false;
      ads.formLoading!.complete();
      await preparing;
      expect(gate.showsPrivacyOptions, isTrue);

      await gate.showPrivacyOptions();
      expect(ads.calls, ['同意の更新', '同意の変更画面']);
      expect(gate.bannerAdUnitId, isNull);
    });

    test('準備の前に変えても、追跡を聞かず、広告も始めない', () async {
      ads.needsTrackingAnswer = true;
      await gate.showPrivacyOptions();

      expect(ads.calls, ['同意の変更画面']);
      expect(gate.bannerAdUnitId, isNull);

      ads.needsTrackingAnswer = false;
      await gate.showPrivacyOptions();
      expect(ads.calls, ['同意の変更画面', '同意の変更画面']);
      expect(gate.bannerAdUnitId, isNull);
    });

    test('準備のあとに同意を取り消して広告を出せなくなったら、広告を下げる', () async {
      await prepare();
      ads.canRequestAds = false;

      await gate.showPrivacyOptions();

      expect(gate.bannerAdUnitId, isNull);
    });

    test('広告の開始を待つ間に同意を取り消したら、広告を出さない', () async {
      ads.starting = Completer();
      final preparing = prepare();
      await pumpEventQueue();
      ads.canRequestAds = false;
      await gate.showPrivacyOptions();
      ads.starting!.complete();
      await preparing;

      expect(gate.bannerAdUnitId, isNull);
    });

    test('準備のあとに同意へ変えて、追跡の答えがまだなら、続けて聞く', () async {
      await prepare();
      ads.needsTrackingAnswer = true;

      await gate.showPrivacyOptions();

      expect(ads.calls.skip(2), ['同意の変更画面', '追跡の確認']);
      expect(gate.bannerAdUnitId, 'banner-id');
    });

    test('画面を出せなければ例外を投げ、広告はそのまま残す', () async {
      await prepare();
      ads.failsToShowPrivacyOptions = true;

      await expectLater(gate.showPrivacyOptions(), throwsException);

      expect(gate.bannerAdUnitId, 'banner-id');
    });

    test('画面が失敗で閉じても、広告を出せなくなっていれば下げる', () async {
      await prepare();
      ads
        ..canRequestAds = false
        ..failsToShowPrivacyOptions = true;

      await expectLater(gate.showPrivacyOptions(), throwsException);

      expect(gate.bannerAdUnitId, isNull);
    });

    test('画面を出せたあとの失敗は、画面の失敗として投げない', () async {
      await prepare();
      ads
        ..needsTrackingAnswer = true
        ..failsToRequestTracking = true;

      await expectLater(gate.showPrivacyOptions(), completes);
    });

    test('広告が出たあとは、状態を調べ直さない', () async {
      await prepare();
      await gate.refreshPrivacyOptions();

      expect(ads.calls, ['同意の更新', '広告の開始']);
    });
  });
}
