import 'dart:async';

import 'package:subslife/core/ads/ad_service.dart';
import 'package:subslife/core/ads/ads_consent.dart';
import 'package:subslife/core/ads/tracking_permission.dart';

/// 同意・追跡・広告の偽物。呼ばれた順を [calls] に残す。
class FakeAds {
  FakeAds({this.adUnitId = 'banner-id'});

  final calls = <String>[];

  String adUnitId;

  /// 圏外などで、同意の情報を取れない。
  bool isOffline = false;

  /// 同意の情報を取るのを、済ませるまで待たせる。
  Completer<void>? updating;

  /// 同意を聞く必要がある地域。
  bool requiresConsent = false;
  bool failsToShowForm = false;
  bool canRequestAds = true;
  bool requiresPrivacyOptions = false;
  bool failsToShowPrivacyOptions = false;
  bool needsTrackingAnswer = false;

  /// 前面に無いときの iOS と同じように、確認を出さずに終わる。
  bool ignoresTrackingRequest = false;
  bool failsToRequestTracking = false;

  /// 同意の画面の読み込みを、済ませるまで待たせる。
  Completer<void>? formLoading;

  /// 広告の開始を、済ませるまで待たせる。
  Completer<void>? starting;
  bool failsToStart = false;

  /// 同意を変える画面を、閉じるまで待たせる。
  Completer<void>? privacyOptionsOpen;

  late final AdService service = _FakeAdService(this);
  late final AdsConsent consent = _FakeConsent(this);
  late final TrackingPermission tracking = _FakeTracking(this);
}

class _FakeAdService extends AdService {
  const _FakeAdService(this._ads);

  final FakeAds _ads;

  @override
  Future<String> resolveBannerAdUnitId() async => _ads.adUnitId;

  @override
  Future<void> initialize() async {
    _ads.calls.add('広告の開始');
    await _ads.starting?.future;
    if (_ads.failsToStart) throw Exception('広告を始められない');
  }
}

class _FakeConsent implements AdsConsent {
  const _FakeConsent(this._ads);

  final FakeAds _ads;

  @override
  Future<void> update() async {
    _ads.calls.add('同意の更新');
    await _ads.updating?.future;
    if (_ads.isOffline) throw Exception('圏外');
  }

  @override
  Future<Future<void> Function()?> loadRequiredForm() async {
    if (!_ads.requiresConsent) return null;
    await _ads.formLoading?.future;
    return () async {
      _ads.calls.add('同意の画面');
      if (_ads.failsToShowForm) throw Exception('画面を出せない');
      _ads.requiresConsent = false;
      _ads.canRequestAds = true;
    };
  }

  @override
  Future<bool> canRequestAds() async => _ads.canRequestAds;

  @override
  Future<bool> requiresPrivacyOptions() async => _ads.requiresPrivacyOptions;

  @override
  Future<void> showPrivacyOptions() async {
    _ads.calls.add('同意の変更画面');
    await _ads.privacyOptionsOpen?.future;
    if (_ads.failsToShowPrivacyOptions) throw Exception('画面を出せない');
  }
}

class _FakeTracking implements TrackingPermission {
  const _FakeTracking(this._ads);

  final FakeAds _ads;

  @override
  Future<bool> needsAnswer() async => _ads.needsTrackingAnswer;

  @override
  Future<void> request() async {
    _ads.calls.add('追跡の確認');
    if (_ads.failsToRequestTracking) throw Exception('確認を出せない');
    if (!_ads.ignoresTrackingRequest) _ads.needsTrackingAnswer = false;
  }
}
