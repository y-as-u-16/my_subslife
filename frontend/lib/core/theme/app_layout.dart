import 'dart:math';

import 'package:flutter/widgets.dart';

extension AppLayout on BuildContext {
  static const _minGutter = 16.0;
  static const _maxContentWidth = 640.0;
  static const _largeTextScale = 1.35;

  /// 画面の左右の余白。タブレットや横向きでは、中身が広がりすぎないように増やす。
  double get gutter {
    final insets = MediaQuery.viewPaddingOf(this);
    final spare = (MediaQuery.sizeOf(this).width - _maxContentWidth) / 2;
    return max(max(_minGutter, spare), max(insets.left, insets.right) + 8);
  }

  /// 端末の文字サイズが大きく、横並びでは収まらない設定か。
  bool get isLargeText =>
      MediaQuery.textScalerOf(this).scale(1) >= _largeTextScale;
}
