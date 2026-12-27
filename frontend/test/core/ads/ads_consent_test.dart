import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/ads/ads_consent.dart';

const _codec = StandardMethodCodec();

/// 同意の SDK が、読み込んだ画面を表す値として返すバイト列（番号 1 の画面）。
final _loadedForm = ByteData.sublistView(
  Uint8List.fromList([0, 131, 3, 1, 0, 0, 0]),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const consent = AdsConsent();
  late List<String> calls;

  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.iOS);
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  ByteData success(Object? value) => _codec.encodeSuccessEnvelope(value);
  ByteData failure() => _codec.encodeErrorEnvelope(code: '2', message: '圏外');

  // 引数は SDK 専用の符号化なので、名前だけを読み取る。
  void answer(Map<String, ByteData> replies) {
    calls = [];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = 'plugins.flutter.io/google_mobile_ads/ump';
    messenger.setMockMessageHandler(channel, (message) async {
      final text = utf8.decode(
        Uint8List.sublistView(message!),
        allowMalformed: true,
      );
      final name = replies.keys.singleWhere(text.contains);
      calls.add(name);
      return replies[name];
    });
    addTearDown(() => messenger.setMockMessageHandler(channel, null));
  }

  test('同意の情報を取れなければ例外にする', () async {
    answer({'requestConsentInfoUpdate': failure()});
    await expectLater(consent.update(), throwsA(isA<AdsConsentException>()));

    answer({'requestConsentInfoUpdate': success(null)});
    await expectLater(consent.update(), completes);
  });

  for (final (name, status) in [('不明', 0), ('不要', 2), ('取得済み', 3)]) {
    test('同意の状態が$nameなら、画面を読み込まない', () async {
      answer({'getConsentStatus': success(status)});

      expect(await consent.loadRequiredForm(), isNull);
    });
  }

  test('同意が必要なら画面を読み込み、頼まれてから出す', () async {
    answer({
      'getConsentStatus': success(1),
      'loadConsentForm': _loadedForm,
      'ConsentForm#show': success(null),
    });

    final show = await consent.loadRequiredForm();
    expect(calls, ['getConsentStatus', 'loadConsentForm']);

    await show!();
    expect(calls.last, 'ConsentForm#show');
  });

  test('同意の画面を読み込めない・出せないときは例外にする', () async {
    answer({'getConsentStatus': success(1), 'loadConsentForm': failure()});
    await expectLater(
      consent.loadRequiredForm(),
      throwsA(isA<AdsConsentException>()),
    );

    answer({
      'getConsentStatus': success(1),
      'loadConsentForm': _loadedForm,
      'ConsentForm#show': failure(),
    });
    final show = await consent.loadRequiredForm();
    await expectLater(show!(), throwsA(isA<AdsConsentException>()));
  });

  test('広告を求めてよいかは、SDK の答えに従う', () async {
    for (final canRequest in [true, false]) {
      answer({'canRequestAds': success(canRequest)});
      expect(await consent.canRequestAds(), canRequest);
    }
  });

  test('同意を変える入口が要るのは、SDK が必要と答えたときだけ', () async {
    for (final (status, expected) in [(0, false), (1, true), (2, false)]) {
      answer({'getPrivacyOptionsRequirementStatus': success(status)});
      expect(await consent.requiresPrivacyOptions(), expected);
    }
  });

  test('同意を変える画面を出せなければ例外にする', () async {
    answer({'showPrivacyOptionsForm': failure()});

    await expectLater(
      consent.showPrivacyOptions(),
      throwsA(isA<AdsConsentException>()),
    );
  });
}
