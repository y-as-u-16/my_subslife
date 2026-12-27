import 'package:flutter/foundation.dart';
import 'package:subslife/core/ads/ad_service.dart';
import 'package:subslife/core/ads/ads_consent.dart';
import 'package:subslife/core/ads/tracking_permission.dart';

/// 配布元の判定 → 同意 → 追跡の許可の順で済ませるまで、広告を出させない。
class AdsGate extends ChangeNotifier {
  AdsGate({
    required AdService ads,
    AdsConsent consent = const AdsConsent(),
    TrackingPermission tracking = const TrackingPermission(),
  }) : _ads = ads,
       _consent = consent,
       _tracking = tracking;

  final AdService _ads;
  final AdsConsent _consent;
  final TrackingPermission _tracking;

  late final Future<String> _resolvedAdUnitId = _ads.resolveBannerAdUnitId();
  bool _isPreparing = false;
  // 設定で先に同意した人にも、`prepare` が済むまでは追跡を聞かず、広告も始めない。
  bool _mayStartAds = false;
  Future<void>? _starting;

  /// null の間は広告を出さない。
  String? get bannerAdUnitId => _bannerAdUnitId;
  String? _bannerAdUnitId;

  /// 同意をあとから変える入口を出すか。
  bool get showsPrivacyOptions => _showsPrivacyOptions;
  bool _showsPrivacyOptions = false;

  /// 確認の画面を出し、済んだら広告を始める。
  ///
  /// 入力の途中に割り込まないよう、[canInterrupt] が false になったらやめる。
  /// 済んでいなければ、次に呼ばれたときにやり直す。圏外などの失敗で広告を出せず、
  /// 時間を空けてもう一度呼べば出せるかもしれないときは true を返す。
  Future<bool> prepare({required bool Function() canInterrupt}) async {
    if (_isPreparing || _bannerAdUnitId != null) return false;
    _isPreparing = true;
    try {
      // 広告を出さない版で確認だけが出ないよう、配布元を先に決める。
      final adUnitId = await _resolvedAdUnitId;
      if (adUnitId.isEmpty) return false;
      final isConsentChecked = await _askConsent(canInterrupt);
      if (!canInterrupt()) return false;
      _mayStartAds = true;
      await _askTracking();
      await _apply(adUnitId);
      return !isConsentChecked && _bannerAdUnitId == null;
    } on Object catch (error) {
      debugPrint('広告の準備に失敗しました: $error');
      return true;
    } finally {
      _isPreparing = false;
    }
  }

  /// 記録が無く `prepare` が始まらない人も同意を変えられるよう、状態だけを確かめる。何も聞かない。
  Future<void> refreshPrivacyOptions() async {
    if (_isPreparing || _bannerAdUnitId != null) return;
    if ((await _resolvedAdUnitId).isEmpty) return;
    await _updateConsent();
  }

  /// 画面を出せなければ例外を投げる。
  Future<void> showPrivacyOptions() async {
    try {
      await _consent.showPrivacyOptions();
    } on Object catch (error) {
      debugPrint('同意を変える画面を出せませんでした: $error');
      rethrow;
    } finally {
      await _applyChangedConsent();
    }
  }

  /// 画面は出せているので、このあとの失敗を「画面を出せなかった」とは伝えない。
  Future<void> _applyChangedConsent() async {
    try {
      await _askTracking();
      await _apply(await _resolvedAdUnitId);
    } on Object catch (error) {
      debugPrint('同意の変更を広告に反映できませんでした: $error');
    }
  }

  Future<bool> _updateConsent() async {
    var isUpdated = false;
    try {
      await _consent.update();
      isUpdated = true;
    } on Object catch (error) {
      // 圏外などで失敗しても、前回までの同意は端末に残っていて、広告も出せる。
      debugPrint('同意の情報を更新できませんでした: $error');
    }
    await _updatePrivacyOptions();
    return isUpdated;
  }

  /// 途中で失敗したら false を返す。
  Future<bool> _askConsent(bool Function() canInterrupt) async {
    if (!await _updateConsent()) return false;
    try {
      final showForm = await _consent.loadRequiredForm();
      if (canInterrupt()) await showForm?.call();
      return true;
    } on Object catch (error) {
      debugPrint('同意の画面を出せませんでした: $error');
      return false;
    }
  }

  Future<void> _askTracking() async {
    if (!_mayStartAds || !await _consent.canRequestAds()) return;
    if (await _tracking.needsAnswer()) await _tracking.request();
  }

  Future<void> _apply(String adUnitId) async {
    await _updatePrivacyOptions();
    if (await _canShowAds(adUnitId)) await _startAds();
    // 広告の開始を待つ間に、設定で同意を取り消されることがあるため、もう一度調べる。
    _bannerAdUnitId = await _canShowAds(adUnitId) ? adUnitId : null;
    notifyListeners();
  }

  Future<void> _startAds() async {
    try {
      await (_starting ??= _ads.initialize());
    } on Object {
      _starting = null;
      rethrow;
    }
  }

  // アプリが前面に無いと、追跡の確認は出ないまま終わる。答えが無いうちは始めず、次に聞き直す。
  Future<bool> _canShowAds(String adUnitId) async =>
      _mayStartAds &&
      adUnitId.isNotEmpty &&
      await _consent.canRequestAds() &&
      !await _tracking.needsAnswer();

  Future<void> _updatePrivacyOptions() async {
    _showsPrivacyOptions = await _consent.requiresPrivacyOptions();
    notifyListeners();
  }
}
