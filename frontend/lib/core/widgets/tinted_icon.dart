import 'package:flutter/material.dart';

/// アイコンの色を薄く敷いた、角の丸い四角。
class TintedIcon extends StatelessWidget {
  const TintedIcon({
    required this.icon,
    required this.color,
    required this.boxSize,
    required this.iconSize,
    required this.borderRadius,
    super.key,
  });

  final IconData icon;
  final Color color;
  final double boxSize;
  final double iconSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) => Container(
    width: boxSize,
    height: boxSize,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(borderRadius),
    ),
    child: Icon(icon, color: color, size: iconSize),
  );
}
