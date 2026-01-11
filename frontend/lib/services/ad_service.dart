import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  // 広告IDの取得（開発時はテスト広告、本番時は環境変数から）
  static String get bannerAdUnitId {
    // デバッグモード時はテスト広告IDを使用
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/6300978111'  // Android用テストID
          : 'ca-app-pub-3940256099942544/2934735716'; // iOS用テストID
    }
    
    // リリースモード時は環境変数から本番広告IDを取得
    final adUnitId = dotenv.env['ADMOB_BANNER_AD_UNIT_ID'] ?? '';
    if (adUnitId.isEmpty) {
      debugPrint('警告: ADMOB_BANNER_AD_UNIT_IDが設定されていません');
    }
    return adUnitId;
  }

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }
}

class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
  }

  void _loadBannerAd() {
    final adUnitId = AdService.bannerAdUnitId;
    
    // 広告IDが空の場合は広告を読み込まない
    if (adUnitId.isEmpty) {
      debugPrint('広告IDが設定されていないため、広告を表示しません');
      return;
    }
    
    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          debugPrint('広告が正常に読み込まれました');
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('バナー広告の読み込みに失敗しました:');
          debugPrint('  エラーコード: ${error.code}');
          debugPrint('  メッセージ: ${error.message}');
          debugPrint('  ドメイン: ${error.domain}');
          
          // 開発モードの場合は詳細なヒントを表示
          if (kDebugMode && error.message.contains('No ad to show')) {
            debugPrint('\n💡 ヒント: テスト広告IDを使用中ですが、広告が表示されない場合:');
            debugPrint('  1. インターネット接続を確認してください');
            debugPrint('  2. AdMobの初期化が完了しているか確認してください');
            debugPrint('  3. エミュレータを再起動してみてください\n');
          }
          
          ad.dispose();
        },
        onAdOpened: (ad) => debugPrint('バナー広告が開かれました'),
        onAdClosed: (ad) => debugPrint('バナー広告が閉じられました'),
      ),
    );

    _bannerAd!.load();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }
}