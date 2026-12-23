import 'package:flutter/widgets.dart';

extension ReducedMotion on BuildContext {
  /// 動きを減らす設定になっているか。
  ///
  /// iOS の「視差効果を減らす」は MediaQuery の disableAnimations に入らない。
  bool get reducesMotion =>
      MediaQuery.disableAnimationsOf(this) ||
      View.of(this).platformDispatcher.accessibilityFeatures.reduceMotion;
}
