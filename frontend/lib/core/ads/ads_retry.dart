import 'package:flutter/widgets.dart';

/// これより短い間隔で広告を求め直さない。
/// https://support.google.com/admob/answer/2936217
const minAdsRetryDelay = Duration(minutes: 1);
const _maxAdsRetryDelay = Duration(minutes: 8);

/// 続けて [failures] 回失敗したあと、次に試すまでの間隔。1 → 2 → 4 → 8 分と広げる。
Duration adsRetryDelay(int failures) {
  var delay = minAdsRetryDelay;
  for (var i = 1; i < failures && delay < _maxAdsRetryDelay; i++) {
    delay *= 2;
  }
  return delay;
}

bool get isAppInForeground {
  final lifecycle = WidgetsBinding.instance.lifecycleState;
  return lifecycle == null || lifecycle == AppLifecycleState.resumed;
}
