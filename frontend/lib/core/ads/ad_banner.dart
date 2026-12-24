import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/ads/ad_service.dart';

/// 読み込めるまでと、読み込めなかったときは場所を取らない。
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final adUnitId = await context.read<AdService>().resolveBannerAdUnitId();
    if (!mounted) return;
    if (adUnitId.isEmpty) {
      debugPrint('出せる広告IDが無いため、広告を表示しません');
      return;
    }

    final bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          debugPrint('広告が正常に読み込まれました');
          if (mounted) setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          _logFailure(error);
          unawaited(ad.dispose());
        },
        onAdOpened: (_) => debugPrint('バナー広告が開かれました'),
        onAdClosed: (_) => debugPrint('バナー広告が閉じられました'),
      ),
    );
    _bannerAd = bannerAd;
    unawaited(bannerAd.load());
  }

  void _logFailure(LoadAdError error) {
    debugPrint('バナー広告の読み込みに失敗しました:');
    debugPrint('  エラーコード: ${error.code}');
    debugPrint('  メッセージ: ${error.message}');
    debugPrint('  ドメイン: ${error.domain}');

    if (kDebugMode && error.message.contains('No ad to show')) {
      debugPrint('\n💡 ヒント: テスト広告IDを使用中ですが、広告が表示されない場合:');
      debugPrint('  1. インターネット接続を確認してください');
      debugPrint('  2. AdMobの初期化が完了しているか確認してください');
      debugPrint('  3. エミュレータを再起動してみてください\n');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bannerAd = _bannerAd;
    if (!_isLoaded || bannerAd == null) return const SizedBox.shrink();

    return Container(
      alignment: Alignment.center,
      width: bannerAd.size.width.toDouble(),
      height: bannerAd.size.height.toDouble(),
      child: AdWidget(ad: bannerAd),
    );
  }

  @override
  void dispose() {
    final bannerAd = _bannerAd;
    if (bannerAd != null) unawaited(bannerAd.dispose());
    super.dispose();
  }
}
