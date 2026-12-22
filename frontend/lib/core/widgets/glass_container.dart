import 'dart:ui';

import 'package:flutter/material.dart';

/// ガラスモーフィズム効果を提供するコンテナウィジェット
/// 2025年のモダンUIトレンドに対応
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius = 16.0,
    this.blur = 10.0,
    this.opacity = 0.1,
    this.border = 1.0,
    this.shadowColor,
    this.gradient,
  });

  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blur;
  final double opacity;
  final double border;
  final Color? shadowColor;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: width,
      height: height,
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              gradient: gradient ?? _getDefaultGradient(isDark),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: _getBorderColor(isDark), width: border),
              boxShadow: [
                BoxShadow(
                  color: shadowColor ?? _getShadowColor(isDark),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Gradient _getDefaultGradient(bool isDark) {
    if (isDark) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: opacity * 0.1),
          Colors.white.withValues(alpha: opacity * 0.05),
        ],
      );
    } else {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: opacity),
          Colors.white.withValues(alpha: opacity * 0.5),
        ],
      );
    }
  }

  Color _getBorderColor(bool isDark) {
    if (isDark) {
      return Colors.white.withValues(alpha: 0.1);
    } else {
      return Colors.white.withValues(alpha: 0.2);
    }
  }

  Color _getShadowColor(bool isDark) {
    if (isDark) {
      return Colors.black.withValues(alpha: 0.3);
    } else {
      return Colors.black.withValues(alpha: 0.1);
    }
  }
}

/// ニューモーフィズム効果を提供するコンテナウィジェット
class NeumorphicContainer extends StatelessWidget {
  const NeumorphicContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius = 16.0,
    this.depth = 8.0,
    this.backgroundColor,
    this.isPressed = false,
  });

  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double depth;
  final Color? backgroundColor;
  final bool isPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor =
        backgroundColor ??
        (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F0F0));

    return Container(
      width: width,
      height: height,
      margin: margin,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: padding,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: isPressed
              ? _getPressedShadows(isDark, depth)
              : _getNormalShadows(isDark, depth),
        ),
        child: child,
      ),
    );
  }

  List<BoxShadow> _getNormalShadows(bool isDark, double depth) {
    if (isDark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.4),
          offset: Offset(depth, depth),
          blurRadius: depth * 2,
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.1),
          offset: Offset(-depth, -depth),
          blurRadius: depth * 2,
        ),
      ];
    } else {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          offset: Offset(depth, depth),
          blurRadius: depth * 2,
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.7),
          offset: Offset(-depth, -depth),
          blurRadius: depth * 2,
        ),
      ];
    }
  }

  List<BoxShadow> _getPressedShadows(bool isDark, double depth) {
    final reducedDepth = depth * 0.5;
    if (isDark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.4),
          offset: Offset(reducedDepth, reducedDepth),
          blurRadius: reducedDepth,
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.05),
          offset: Offset(-reducedDepth, -reducedDepth),
          blurRadius: reducedDepth,
        ),
      ];
    } else {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          offset: Offset(reducedDepth, reducedDepth),
          blurRadius: reducedDepth,
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.5),
          offset: Offset(-reducedDepth, -reducedDepth),
          blurRadius: reducedDepth,
        ),
      ];
    }
  }
}
