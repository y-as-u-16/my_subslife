import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:subslife/core/ads/app_distribution.dart';

class AdService {
  const AdService({
    this.isDebug = kDebugMode,
    this.readDistribution = readAppDistribution,
  });

  // Google が公開しているテスト用の広告 ID。
  static const _androidTestBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const _iosTestBannerId = 'ca-app-pub-3940256099942544/2934735716';

  final bool isDebug;
  final Future<AppDistribution> Function() readDistribution;

  /// 広告を出さないときは空文字。
  Future<String> resolveBannerAdUnitId() async {
    if (isDebug) {
      return defaultTargetPlatform == TargetPlatform.android
          ? _androidTestBannerId
          : _iosTestBannerId;
    }
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return _productionBannerId;
    }
    return switch (await readDistribution()) {
      AppDistribution.testFlight => _iosTestBannerId,
      AppDistribution.appStore => _productionBannerId,
      // 本番だと自分の表示が無効なトラフィックになりえ、テスト用だと利用者に見えてしまう。
      AppDistribution.unknown => '',
    };
  }

  String get _productionBannerId {
    final adUnitId = dotenv.env['ADMOB_BANNER_AD_UNIT_ID'] ?? '';
    if (adUnitId.isEmpty) {
      debugPrint('警告: ADMOB_BANNER_AD_UNIT_IDが設定されていません');
    }
    return adUnitId;
  }

  Future<void> initialize() => MobileAds.instance.initialize();
}
