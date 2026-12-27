import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// 広告の同意（UMP）の呼び出し。順番の決まりは `AdsGate` に置き、ここには持たせない。
class AdsConsent {
  const AdsConsent();

  /// シミュレータをヨーロッパの端末として扱う。デバッグ実行でだけ効く。
  static const _debugsEea = bool.fromEnvironment('ADS_DEBUG_EEA');

  Future<void> update() {
    final updated = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(
        consentDebugSettings: kDebugMode && _debugsEea
            ? ConsentDebugSettings(
                debugGeography: DebugGeography.debugGeographyEea,
              )
            : null,
      ),
      updated.complete,
      (error) => updated.completeError(AdsConsentException(error)),
    );
    return updated.future;
  }

  /// 同意を聞く画面。聞かなくてよい人には null。読み込みに時間がかかるため、表示とは分けておく。
  Future<Future<void> Function()?> loadRequiredForm() async {
    final status = await ConsentInformation.instance.getConsentStatus();
    if (status != ConsentStatus.required) return null;

    final loaded = Completer<ConsentForm>();
    ConsentForm.loadConsentForm(
      loaded.complete,
      (error) => loaded.completeError(AdsConsentException(error)),
    );
    final form = await loaded.future;
    return () => _untilDismissed(form.show);
  }

  Future<bool> canRequestAds() => ConsentInformation.instance.canRequestAds();

  /// 同意をあとから変えられるようにする義務がある人か。
  Future<bool> requiresPrivacyOptions() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  Future<void> showPrivacyOptions() =>
      _untilDismissed(ConsentForm.showPrivacyOptionsForm);

  static Future<void> _untilDismissed(
    void Function(OnConsentFormDismissedListener onDismissed) show,
  ) {
    final dismissed = Completer<void>();
    show((error) {
      if (error == null) {
        dismissed.complete();
      } else {
        dismissed.completeError(AdsConsentException(error));
      }
    });
    return dismissed.future;
  }
}

class AdsConsentException implements Exception {
  const AdsConsentException(this.error);

  final FormError error;

  @override
  String toString() => '広告の同意の処理に失敗しました（${error.errorCode}）: ${error.message}';
}
