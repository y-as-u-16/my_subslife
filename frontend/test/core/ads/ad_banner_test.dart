import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/ads/ad_banner.dart';
import 'package:subslife/core/ads/ad_service.dart';

class _PendingAds extends AdService {
  _PendingAds(this.adUnitId);

  final Completer<String> adUnitId;

  @override
  Future<String> resolveBannerAdUnitId() => adUnitId.future;
}

void main() {
  late List<String> loads;

  // setUp で作ると、待っている処理がテスト用の時計の外で動き、pump で進まない。
  Future<Completer<String>> pumpBanner(WidgetTester tester) async {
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
    final adUnitId = Completer<String>();
    await tester.pumpWidget(
      Provider<AdService>.value(
        value: _PendingAds(adUnitId),
        child: const AdBanner(),
      ),
    );
    return adUnitId;
  }

  testWidgets('広告 ID が決まるまで広告を読み込まない', (tester) async {
    final adUnitId = await pumpBanner(tester);
    await tester.pump(const Duration(seconds: 30));
    expect(loads, isEmpty);

    adUnitId.complete('chosen-banner-id');
    await tester.pump();

    expect(loads, [contains('chosen-banner-id')]);
  });

  testWidgets('広告 ID が空なら広告を読み込まない', (tester) async {
    final adUnitId = await pumpBanner(tester);

    adUnitId.complete('');
    await tester.pump();

    expect(loads, isEmpty);
  });

  testWidgets('広告 ID が決まる前に画面が閉じたら広告を読み込まない', (tester) async {
    final adUnitId = await pumpBanner(tester);
    await tester.pumpWidget(const SizedBox());

    adUnitId.complete('chosen-banner-id');
    await tester.pump();

    expect(loads, isEmpty);
  });
}
