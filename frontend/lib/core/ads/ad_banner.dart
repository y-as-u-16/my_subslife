import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/ads/ads_gate.dart';

/// 同意などの確認が済むまで、読み込めるまで、読み込めなかったときは場所を取らない。
class AdBanner extends StatelessWidget {
  const AdBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final adUnitId = context.select((AdsGate gate) => gate.bannerAdUnitId);
    if (adUnitId == null) return const SizedBox.shrink();
    return _LoadedBanner(key: ValueKey(adUnitId), adUnitId: adUnitId);
  }
}

class _LoadedBanner extends StatefulWidget {
  const _LoadedBanner({required this.adUnitId, super.key});

  final String adUnitId;

  @override
  State<_LoadedBanner> createState() => _LoadedBannerState();
}

class _LoadedBannerState extends State<_LoadedBanner> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final bannerAd = BannerAd(
      adUnitId: widget.adUnitId,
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
