import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/ads/ad_service.dart';
import 'package:subslife/core/ads/app_distribution.dart';

const _productionId = 'production-banner-id';
const _iosTestId = 'ca-app-pub-3940256099942544/2934735716';
const _androidTestId = 'ca-app-pub-3940256099942544/6300978111';

void main() {
  setUp(
    () => dotenv.loadFromString(
      envString: 'ADMOB_BANNER_AD_UNIT_ID=$_productionId',
    ),
  );

  Future<String> resolve({
    required TargetPlatform platform,
    required bool isDebug,
    AppDistribution? distribution,
  }) async {
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    return AdService(
      isDebug: isDebug,
      readDistribution: () async => distribution ?? fail('配布元を調べてはいけない'),
    ).resolveBannerAdUnitId();
  }

  group('iOS のリリースビルド', () {
    test('TestFlight 版はテスト広告を選ぶ', () async {
      final id = await resolve(
        platform: TargetPlatform.iOS,
        isDebug: false,
        distribution: AppDistribution.testFlight,
      );
      expect(id, _iosTestId);
    });

    test('App Store 版は本番の広告を選ぶ', () async {
      final id = await resolve(
        platform: TargetPlatform.iOS,
        isDebug: false,
        distribution: AppDistribution.appStore,
      );
      expect(id, _productionId);
    });

    test('配布元が分からなければ広告を出さない', () async {
      final id = await resolve(
        platform: TargetPlatform.iOS,
        isDebug: false,
        distribution: AppDistribution.unknown,
      );
      expect(id, isEmpty);
    });

    test('App Store 版で本番の広告 ID が無ければ空文字を返す', () async {
      dotenv.loadFromString(envString: 'OTHER=1');
      final id = await resolve(
        platform: TargetPlatform.iOS,
        isDebug: false,
        distribution: AppDistribution.appStore,
      );
      expect(id, isEmpty);
    });
  });

  test('Android のリリースビルドは配布元を調べずに本番の広告を選ぶ', () async {
    final id = await resolve(platform: TargetPlatform.android, isDebug: false);
    expect(id, _productionId);
  });

  test('デバッグビルドは配布元を調べずにテスト広告を選ぶ', () async {
    expect(
      await resolve(platform: TargetPlatform.iOS, isDebug: true),
      _iosTestId,
    );
    expect(
      await resolve(platform: TargetPlatform.android, isDebug: true),
      _androidTestId,
    );
  });

  test('何も渡さなければ、iOS に問い合わせて配布元を調べる', () {
    expect(const AdService().readDistribution, same(readAppDistribution));
    expect(const AdService().isDebug, kDebugMode);
  });
}
