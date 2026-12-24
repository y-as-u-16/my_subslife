import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// 緑の面に置く、丸いボタン。
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    super.key,
  });

  static const _size = 44.0;

  final IconData icon;

  /// 読み上げと長押しで伝える、ボタンの役割。
  final String label;

  final VoidCallback? onPressed;

  /// 画面でいちばん使う操作なら true。コインの色で目立たせる。
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon, size: 24),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(_size),
        padding: EdgeInsets.zero,
        backgroundColor: isPrimary ? colors.coin : colors.heroTile,
        foregroundColor: isPrimary ? colors.onCoin : colors.onHero,
        disabledBackgroundColor: colors.heroTile,
        disabledForegroundColor: colors.onHero.withValues(alpha: 0.4),
      ),
    );
  }
}
