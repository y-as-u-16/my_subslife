import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/ads/ads_gate.dart';
import 'package:subslife/core/ads/ads_retry.dart';
import 'package:subslife/core/time/clock.dart';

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
  late final Clock _clock = context.read();
  late final AppLifecycleListener _lifecycle;
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  int _failures = 0;
  DateTime? _lastFailedAt;
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: () => _retry?.cancel(),
      onResume: _loadAfterResume,
    );
    if (isAppInForeground) _load();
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
        onAdFailedToLoad: _onFailedToLoad,
        onAdOpened: (_) => debugPrint('バナー広告が開かれました'),
        onAdClosed: (_) => debugPrint('バナー広告が閉じられました'),
      ),
    );
    _bannerAd = bannerAd;
    unawaited(bannerAd.load());
  }

  void _onFailedToLoad(Ad ad, LoadAdError error) {
    _logFailure(error);
    // AdMob の自動更新が失敗したときも呼ばれる。出ている広告は残り、次の更新も SDK が行う。
    if (_isLoaded || !mounted) return;
    unawaited(ad.dispose());
    _bannerAd = null;
    _failures++;
    _lastFailedAt = _clock();
    if (isAppInForeground) _loadAfter(adsRetryDelay(_failures));
  }

  void _loadAfterResume() {
    _failures = 0;
    if (_bannerAd != null) return;
    final delay = _untilNextLoad;
    if (delay > Duration.zero) {
      _loadAfter(delay);
    } else {
      _load();
    }
  }

  Duration get _untilNextLoad {
    final lastFailedAt = _lastFailedAt;
    if (lastFailedAt == null) return Duration.zero;
    final elapsed = _clock().difference(lastFailedAt);
    // 端末の時計を戻されると負になり、そのまま引くと待ち時間が延びてしまう。
    if (elapsed.isNegative) return minAdsRetryDelay;
    return minAdsRetryDelay - elapsed;
  }

  void _loadAfter(Duration delay) {
    _retry?.cancel();
    _retry = Timer(delay, _load);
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
    _lifecycle.dispose();
    _retry?.cancel();
    if (bannerAd != null) unawaited(bannerAd.dispose());
    super.dispose();
  }
}
