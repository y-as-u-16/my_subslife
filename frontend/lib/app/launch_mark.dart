import 'dart:math';

import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// アイコンと同じ、輪とコインのマーク。
///
/// OS の起動画面に重ねるので、形と大きさは design/ の SVG とそろえる。
class LaunchMark extends StatelessWidget {
  const LaunchMark({super.key});

  static const _side = 160.0;
  static const _trackOpacity = 0.16;

  /// 輪の残りの部分の色。
  static Color trackOf(AppColors colors) => Color.alphaBlend(
    colors.key.withValues(alpha: _trackOpacity),
    colors.background,
  );

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(_side),
    painter: _LaunchMarkPainter(context.colors),
  );
}

class _LaunchMarkPainter extends CustomPainter {
  const _LaunchMarkPainter(this.colors);

  static const _canvas = 1024.0;
  static const _ringRadius = 300.0;
  static const _ringWidth = 92.0;
  static const _coinRadius = 142.0;
  static const _sweep = 5 / 4 * pi;

  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / _canvas);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _ringWidth
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(
        Offset.zero,
        _ringRadius,
        ring..color = LaunchMark.trackOf(colors),
      )
      ..drawArc(
        Rect.fromCircle(center: Offset.zero, radius: _ringRadius),
        -pi / 2,
        _sweep,
        false,
        ring..color = colors.key,
      )
      ..drawCircle(Offset.zero, _coinRadius, Paint()..color = colors.coin);
  }

  @override
  bool shouldRepaint(_LaunchMarkPainter oldDelegate) =>
      colors != oldDelegate.colors;
}
