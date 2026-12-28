import 'dart:math';

import 'package:flutter/material.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/reduced_motion.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/money_text.dart';
import 'package:subslife/features/home/presentation/home_view_model.dart';

/// 予算をどれだけ使ったかを示すリング。先端のコインが、使った分だけ進む。
class BudgetRing extends StatelessWidget {
  const BudgetRing({
    required this.remaining,
    required this.monthlyBudget,
    required this.progress,
    required this.status,
    super.key,
  });

  static const _diameter = 230.0;
  static const _textWidth = 156.0;
  static const _duration = Duration(milliseconds: 700);

  /// 予算の残り。超えた分は負になる。
  final Money remaining;
  final Money monthlyBudget;

  /// 使った割合（0〜1）。
  final double progress;
  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: context.reducesMotion ? Duration.zero : _duration,
      curve: Curves.easeOutCubic,
      builder: (_, value, child) => CustomPaint(
        painter: _RingPainter(
          progress: value,
          track: colors.heroTrack,
          arc: switch (status) {
            BudgetStatus.good => colors.heroArc,
            BudgetStatus.warning => colors.heroWarning,
            BudgetStatus.exceeded => colors.heroDanger,
          },
          coin: colors.coin,
          background: colors.hero,
        ),
        child: child,
      ),
      child: SizedBox.square(
        dimension: _diameter,
        child: Center(
          child: SizedBox(
            width: _textWidth,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: MergeSemantics(child: _buildTexts(context)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTexts(BuildContext context) {
    final l10n = context.l10n;
    final labelStyle = context.heroLabelStyle;
    return Column(
      children: [
        // 色だけに頼らず、言葉でも予算の状態を伝える。
        Text(switch (status) {
          BudgetStatus.good => l10n.homeBudgetLeft,
          BudgetStatus.warning => l10n.homeBudgetWarning,
          BudgetStatus.exceeded => l10n.homeBudgetExceeded,
        }, style: labelStyle),
        MoneyText(
          remaining.withAmount(remaining.amount.abs()),
          style: context.heroValueStyle,
        ),
        Text(
          l10n.homeBudgetUsed(
            (progress * 100).round(),
            l10n.moneyLabel(monthlyBudget),
          ),
          style: labelStyle,
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.arc,
    required this.coin,
    required this.background,
  });

  static const _strokeWidth = 20.0;
  static const _coinRadius = 17.0;
  static const _coinBorder = 5.0;
  static const _top = -pi / 2;

  final double progress;
  final Color track;
  final Color arc;
  final Color coin;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - _coinRadius - _coinBorder;
    final sweep = 2 * pi * progress;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas
      ..drawCircle(center, radius, stroke..color = track)
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        _top,
        sweep,
        false,
        stroke..color = arc,
      );

    final tip = center + Offset.fromDirection(_top + sweep, radius);
    canvas
      ..drawCircle(tip, _coinRadius + _coinBorder, Paint()..color = background)
      ..drawCircle(tip, _coinRadius, Paint()..color = coin);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      track != oldDelegate.track ||
      arc != oldDelegate.arc ||
      coin != oldDelegate.coin ||
      background != oldDelegate.background;
}
