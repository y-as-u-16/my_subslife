import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// ニューモーフィズムスタイルのコンテナ
///
/// 浮き出し（凸）またはへこみ（凹）効果を持つコンテナ
enum NeumorphicType {
  convex,   // 浮き出し
  concave,  // へこみ
  flat,     // フラット（影のみ）
  pressed,  // 押された状態
}

class NeumorphicContainer extends StatelessWidget {
  final Widget? child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final NeumorphicType type;
  final Color? color;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final bool isCircle;

  const NeumorphicContainer({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius = 20,
    this.type = NeumorphicType.convex,
    this.color,
    this.gradient,
    this.onTap,
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    final containerColor = color ?? AppColors.surface;

    List<BoxShadow> shadows;
    switch (type) {
      case NeumorphicType.convex:
        shadows = AppColors.neumorphicConvex;
        break;
      case NeumorphicType.concave:
        shadows = AppColors.neumorphicConcave;
        break;
      case NeumorphicType.flat:
        shadows = AppColors.neumorphicSoft;
        break;
      case NeumorphicType.pressed:
        shadows = AppColors.neumorphicPressed;
        break;
    }

    final decoration = BoxDecoration(
      color: gradient == null ? containerColor : null,
      gradient: gradient,
      borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
      shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      boxShadow: shadows,
    );

    final container = Container(
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      decoration: decoration,
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: container,
      );
    }

    return container;
  }
}

/// ニューモーフィズムボタン
class NeumorphicButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Gradient? gradient;
  final double? width;
  final double? height;
  final bool isCircle;

  const NeumorphicButton({
    super.key,
    required this.child,
    this.onPressed,
    this.borderRadius = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    this.color,
    this.gradient,
    this.width,
    this.height,
    this.isCircle = false,
  });

  @override
  State<NeumorphicButton> createState() => _NeumorphicButtonState();
}

class _NeumorphicButtonState extends State<NeumorphicButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        width: widget.width,
        height: widget.height,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.gradient == null ? (widget.color ?? AppColors.surface) : null,
          gradient: widget.gradient,
          borderRadius: widget.isCircle ? null : BorderRadius.circular(widget.borderRadius),
          shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
          boxShadow: _isPressed
              ? AppColors.neumorphicPressed
              : AppColors.neumorphicConvex,
        ),
        child: widget.child,
      ),
    );
  }
}

/// ニューモーフィズムアイコンボタン
class NeumorphicIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color? iconColor;
  final Color? backgroundColor;

  const NeumorphicIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 48,
    this.iconColor,
    this.backgroundColor,
  });

  @override
  State<NeumorphicIconButton> createState() => _NeumorphicIconButtonState();
}

class _NeumorphicIconButtonState extends State<NeumorphicIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.backgroundColor ?? AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: _isPressed
              ? AppColors.neumorphicPressed
              : AppColors.neumorphicSoft,
        ),
        child: Icon(
          widget.icon,
          color: widget.iconColor ?? AppColors.textSecondary,
          size: widget.size * 0.5,
        ),
      ),
    );
  }
}

/// ニューモーフィズムカード
class NeumorphicCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final VoidCallback? onTap;

  const NeumorphicCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.borderRadius = 24,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NeumorphicContainer(
      padding: padding,
      margin: margin,
      borderRadius: borderRadius,
      type: NeumorphicType.convex,
      onTap: onTap,
      child: child,
    );
  }
}

/// ニューモーフィズムプログレスバー
class NeumorphicProgressBar extends StatelessWidget {
  final double progress;
  final double height;
  final Color? progressColor;
  final Color? backgroundColor;
  final Gradient? progressGradient;

  const NeumorphicProgressBar({
    super.key,
    required this.progress,
    this.height = 12,
    this.progressColor,
    this.backgroundColor,
    this.progressGradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.surface,
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: AppColors.neumorphicConcave,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: progress.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: progressGradient == null
                  ? (progressColor ?? AppColors.primary)
                  : null,
              gradient: progressGradient,
              borderRadius: BorderRadius.circular(height / 2),
            ),
          ),
        ),
      ),
    );
  }
}

/// ニューモーフィズムスイッチ
class NeumorphicSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const NeumorphicSwitch({
    super.key,
    required this.value,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged?.call(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 56,
        height: 32,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: value ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: value
              ? AppColors.neumorphicPressed
              : AppColors.neumorphicConcave,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? Colors.white : AppColors.textSecondary,
              shape: BoxShape.circle,
              boxShadow: AppColors.neumorphicSoft,
            ),
          ),
        ),
      ),
    );
  }
}

/// ニューモーフィズムテキストフィールド
class NeumorphicTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final int? maxLines;

  const NeumorphicTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.neumorphicConcave,
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        onChanged: onChanged,
        maxLines: maxLines,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          labelText: labelText,
          hintStyle: const TextStyle(color: AppColors.textTertiary),
          labelStyle: const TextStyle(color: AppColors.textSecondary),
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, color: AppColors.textSecondary)
              : null,
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}