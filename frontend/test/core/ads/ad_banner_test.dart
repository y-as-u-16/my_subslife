import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/ads/ad_banner.dart';
import 'package:subslife/core/ads/ads_gate.dart';

import '../../support/fake_ads.dart';

void main() {
  late List<String> loads;
  late FakeAds ads;
  late AdsGate gate;

  Future<void> pumpBanner(WidgetTester tester) async {
    loads = [];
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'plugins.flutter.io/google_mobile_ads',
      (message) async {
        final text = utf8.decode(
          message!.buffer.asUint8List(
            message.offsetInBytes,
            message.lengthInBytes,
          ),
          allowMalformed: true,
        );
        if (text.contains('loadBannerAd')) loads.add(text);
        return const StandardMethodCodec().encodeSuccessEnvelope(null);
      },
    );
    ads = FakeAds(adUnitId: 'chosen-banner-id');
    gate = AdsGate(
      ads: ads.service,
      consent: ads.consent,
      tracking: ads.tracking,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: gate, child: const AdBanner()),
    );
  }

  testWidgets('確認が済むまで広告を読み込まず、済んだら 1 回だけ読み込む', (tester) async {
    await pumpBanner(tester);
    await tester.pump(const Duration(seconds: 30));
    expect(loads, isEmpty);

    await gate.prepare(canInterrupt: () => true);
    await tester.pump();
    expect(loads, [contains('chosen-banner-id')]);

    await gate.showPrivacyOptions();
    await tester.pump();

    expect(loads, [contains('chosen-banner-id')]);
  });

  testWidgets('広告の開始を待つ間は読み込まず、始まったら読み込む', (tester) async {
    await pumpBanner(tester);
    ads.starting = Completer();
    final preparing = gate.prepare(canInterrupt: () => true);
    await tester.pump();
    await tester.pump();
    expect(loads, isEmpty);

    ads.starting!.complete();
    await preparing;
    await tester.pump();

    expect(loads, [contains('chosen-banner-id')]);
  });

  testWidgets('同意が得られなければ広告を読み込まない', (tester) async {
    await pumpBanner(tester);
    ads.canRequestAds = false;

    await gate.prepare(canInterrupt: () => true);
    await tester.pump();

    expect(loads, isEmpty);
  });
}
