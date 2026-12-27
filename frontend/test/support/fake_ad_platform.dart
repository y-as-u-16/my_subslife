import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// 送受信の形はパッケージの外に公開されていない。
// ignore: implementation_imports
import 'package:google_mobile_ads/src/ad_instance_manager.dart';

/// 広告の SDK（iOS 側）の偽物。読み込みと破棄の依頼を残し、結果を返す。
class FakeAdPlatform {
  FakeAdPlatform(this._tester) {
    _messenger
      ..setMockMessageHandler(_adsChannel, _receive)
      ..setMockMethodCallHandler(SystemChannels.platform_views, (_) async => 1);
    addTearDown(() {
      _messenger
        ..setMockMessageHandler(_adsChannel, null)
        ..setMockMethodCallHandler(SystemChannels.platform_views, null);
    });
  }

  static const _adsChannel = 'plugins.flutter.io/google_mobile_ads';
  static final _codec = StandardMethodCodec(_LoadErrorCodec());

  final WidgetTester _tester;
  final loads = <({int adId, String adUnitId})>[];
  final disposedAdIds = <int>[];

  TestDefaultBinaryMessenger get _messenger =>
      _tester.binding.defaultBinaryMessenger;

  Future<void> succeed() => _send('onAdLoaded', {'responseInfo': null});

  Future<void> fail() =>
      _send('onAdFailedToLoad', {'loadAdError': const _LoadError()});

  Future<void> _send(String eventName, Map<String, Object?> arguments) async {
    await _messenger.handlePlatformMessage(
      _adsChannel,
      _codec.encodeMethodCall(
        MethodCall('onAdEvent', {
          'adId': loads.last.adId,
          'eventName': eventName,
          ...arguments,
        }),
      ),
      (_) {},
    );
    await _tester.pump();
  }

  Future<ByteData?> _receive(ByteData? message) async {
    final call = _codec.decodeMethodCall(message);
    final arguments = call.arguments;
    if (arguments is Map) {
      final adId = arguments['adId'] as int;
      switch (call.method) {
        case 'loadBannerAd':
          loads.add((adId: adId, adUnitId: arguments['adUnitId'] as String));
        case 'disposeAd':
          disposedAdIds.add(adId);
      }
    }
    return _codec.encodeSuccessEnvelope(null);
  }
}

class _LoadError {
  const _LoadError();
}

class _LoadErrorCodec extends AdMessageCodec {
  static const _loadAdErrorType = 133;
  static const _networkError = 2;

  @override
  void writeValue(WriteBuffer buffer, dynamic value) {
    if (value is! _LoadError) return super.writeValue(buffer, value);
    buffer.putUint8(_loadAdErrorType);
    writeValue(buffer, _networkError);
    writeValue(buffer, 'com.google.admob');
    writeValue(buffer, '圏外');
    writeValue(buffer, null);
  }
}
