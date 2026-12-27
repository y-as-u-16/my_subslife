import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

@visibleForTesting
const trackingPermissionChannel = MethodChannel('subslife/tracking_permission');

/// iOS の追跡の許可（ATT）。
class TrackingPermission {
  const TrackingPermission();

  /// まだ答えておらず、聞いてよい人か。
  Future<bool> needsAnswer() async {
    try {
      final state = await trackingPermissionChannel
          .invokeMapMethod<String, Object?>('state');
      return state != null &&
          state['isNotDetermined'] == true &&
          _allowsRequest(
            gdprApplies: state['gdprApplies'],
            purposeConsents: state['purposeConsents'],
          );
    } on PlatformException catch (error) {
      debugPrint('追跡の許可の状態を調べられませんでした: $error');
    } on MissingPluginException catch (error) {
      debugPrint('追跡の許可の状態を調べられませんでした: $error');
    }
    return false;
  }

  /// 答えが出るまで待つ。断られても例外は投げない。
  Future<void> request() =>
      trackingPermissionChannel.invokeMethod<void>('request');

  /// ヨーロッパの同意を断った人に、続けて追跡を聞かない。
  ///
  /// 先頭の文字が目的 1「端末の情報の保存と読み取り」で、広告識別子の利用はこれに当たる。
  /// https://developers.google.com/admob/ios/privacy/gdpr
  static bool _allowsRequest({
    required Object? gdprApplies,
    required Object? purposeConsents,
  }) {
    if (gdprApplies != 1) return true;
    return purposeConsents is String && purposeConsents.startsWith('1');
  }
}
