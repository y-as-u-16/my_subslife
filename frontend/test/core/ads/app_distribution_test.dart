import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/ads/app_distribution.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void answer(Future<Object?>? Function(MethodCall call) handler) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(appDistributionChannel, handler);
    addTearDown(
      () => messenger.setMockMethodCallHandler(appDistributionChannel, null),
    );
  }

  test('レシートの名前が sandboxReceipt なら TestFlight と見なす', () async {
    final calls = <String>[];
    answer((call) async {
      calls.add(call.method);
      return 'sandboxReceipt';
    });

    expect(await readAppDistribution(), AppDistribution.testFlight);
    expect(calls, ['receiptFileName']);
  });

  test('レシートの名前が receipt なら App Store と見なす', () async {
    answer((_) async => 'receipt');

    expect(await readAppDistribution(), AppDistribution.appStore);
  });

  for (final name in [null, '', 'Receipt', 'sandboxReceipt2']) {
    test('レシートの名前が $name なら不明と見なす', () async {
      answer((_) async => name);

      expect(await readAppDistribution(), AppDistribution.unknown);
    });
  }

  test('iOS 側が失敗を返したら不明と見なす', () async {
    answer((_) async => throw PlatformException(code: 'failed'));

    expect(await readAppDistribution(), AppDistribution.unknown);
  });

  test('iOS 側に受け口が無ければ不明と見なす', () async {
    expect(await readAppDistribution(), AppDistribution.unknown);
  });

  test('iOS 側の受け口と名前がそろっている', () {
    final swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();

    expect(swift, contains('name: "${appDistributionChannel.name}"'));
    expect(swift, contains('call.method == "receiptFileName"'));
  });
}
