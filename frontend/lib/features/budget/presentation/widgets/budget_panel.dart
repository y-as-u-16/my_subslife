import 'package:flutter/material.dart';
import 'package:subslife/core/widgets/animated_card.dart';

/// アイコンと見出しの付いた、薄い色のカード。
class BudgetPanel extends StatelessWidget {
  const BudgetPanel({
    required this.delay,
    required this.color,
    required this.lightColor,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
    super.key,
  });

  /// 現れ始めるまでの時間（ミリ秒）。
  final int delay;

  final Color color;
  final Color lightColor;
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedCard(
    delay: delay,
    child: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.08),
            lightColor.withValues(alpha: 0.04),
            Colors.white.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_buildTitle(), child],
        ),
      ),
    ),
  );

  Widget _buildTitle() => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color, lightColor]),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: PanelTitle(title: title, subtitle: subtitle, color: color),
      ),
    ],
  );
}

class PanelTitle extends StatelessWidget {
  const PanelTitle({
    required this.title,
    required this.subtitle,
    required this.color,
    super.key,
  });

  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
