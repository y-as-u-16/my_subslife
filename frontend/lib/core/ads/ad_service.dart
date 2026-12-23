import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  const AdService();

  // Google が公開しているテスト用の広告 ID。
  static const _androidTestBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const _iosTestBannerId = 'ca-app-pub-3940256099942544/2934735716';

  /// 設定されていなければ空文字。
  String get bannerAdUnitId {
    if (kDebugMode) {
      return Platform.isAndroid ? _androidTestBannerId : _iosTestBannerId;
    }
    final adUnitId = dotenv.env['ADMOB_BANNER_AD_UNIT_ID'] ?? '';
    if (adUnitId.isEmpty) {
      debugPrint('警告: ADMOB_BANNER_AD_UNIT_IDが設定されていません');
    }
    return adUnitId;
  }

  Future<void> initialize() => MobileAds.instance.initialize();
}
