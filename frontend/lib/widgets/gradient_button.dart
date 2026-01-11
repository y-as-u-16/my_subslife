import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// グラデーション効果付きボタンウィジェット
class GradientButton extends StatefulWidget {
  const GradientButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.gradient,
    this.width,
    this.height = 48.0,
    this.borderRadius = 12.0,
    this.elevation = 2.0,
    this.shadowColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    this.isLoading = false,
    this.enabled = true,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Gradient? gradient;
  final double? width;
  final double height;
  final double borderRadius;
  final double elevation;
  final Color? shadowColor;
  final EdgeInsetsGeometry padding;
  final bool isLoading;
  final bool enabled;

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.enabled && !widget.isLoading) {
      _controller.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.enabled && !widget.isLoading) {
      _controller.reverse();
      widget.onPressed?.call();
    }
  }

  void _handleTapCancel() {
    if (widget.enabled && !widget.isLoading) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradient = widget.gradient ?? AppColors.primaryLinearGradient;
    final isDisabled = !widget.enabled || widget.isLoading;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                gradient: isDisabled
                    ? LinearGradient(
                        colors: [Colors.grey[300]!, Colors.grey[400]!],
                      )
                    : gradient,
                borderRadius: BorderRadius.circular(widget.borderRadius),
                boxShadow: [
                  if (!isDisabled)
                    BoxShadow(
                      color:
                          widget.shadowColor ??
                          AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: widget.elevation * 2,
                      offset: Offset(0, widget.elevation),
                      spreadRadius: 0,
                    ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: InkWell(
                  onTap: isDisabled ? null : () {},
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  splashColor: Colors.white.withValues(alpha: 0.1),
                  highlightColor: Colors.white.withValues(alpha: 0.05),
                  child: Container(
                    padding: widget.padding,
                    child: widget.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : widget.child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// アウトライン付きグラデーションボタン
class OutlinedGradientButton extends StatefulWidget {
  const OutlinedGradientButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.gradient,
    this.width,
    this.height = 48.0,
    this.borderRadius = 12.0,
    this.borderWidth = 2.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    this.enabled = true,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Gradient? gradient;
  final double? width;
  final double height;
  final double borderRadius;
  final double borderWidth;
  final EdgeInsetsGeometry padding;
  final bool enabled;

  @override
  State<OutlinedGradientButton> createState() => _OutlinedGradientButtonState();
}

class _OutlinedGradientButtonState extends State<OutlinedGradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = widget.gradient ?? AppColors.primaryLinearGradient;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: (_) => widget.enabled ? _controller.forward() : null,
            onTapUp: (_) {
              if (widget.enabled) {
                _controller.reverse();
                widget.onPressed?.call();
              }
            },
            onTapCancel: () => widget.enabled ? _controller.reverse() : null,
            child: Container(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                gradient: widget.enabled ? gradient : null,
                color: widget.enabled ? null : Colors.grey[300],
              ),
              child: Container(
                margin: EdgeInsets.all(widget.borderWidth),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(
                    widget.borderRadius - widget.borderWidth,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(
                    widget.borderRadius - widget.borderWidth,
                  ),
                  child: InkWell(
                    onTap: widget.enabled ? () {} : null,
                    borderRadius: BorderRadius.circular(
                      widget.borderRadius - widget.borderWidth,
                    ),
                    child: Container(
                      padding: widget.padding,
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// フローティングなグラデーションFAB
class GradientFloatingActionButton extends StatefulWidget {
  const GradientFloatingActionButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.gradient,
    this.size = 56.0,
    this.elevation = 6.0,
    this.shadowColor,
    this.heroTag,
  });

  final VoidCallback onPressed;
  final Widget child;
  final Gradient? gradient;
  final double size;
  final double elevation;
  final Color? shadowColor;
  final Object? heroTag;

  @override
  State<GradientFloatingActionButton> createState() =>
      _GradientFloatingActionButtonState();
}

class _GradientFloatingActionButtonState
    extends State<GradientFloatingActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _elevationAnimation = Tween<double>(
      begin: widget.elevation,
      end: widget.elevation + 4,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = widget.gradient ?? AppColors.secondaryLinearGradient;

    return Hero(
      tag: widget.heroTag ?? "gradient_fab",
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                gradient: gradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color:
                        widget.shadowColor ??
                        AppColors.secondary.withValues(alpha: 0.3),
                    blurRadius: _elevationAnimation.value * 2,
                    offset: Offset(0, _elevationAnimation.value / 2),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: widget.onPressed,
                  onTapDown: (_) => _controller.forward(),
                  onTapUp: (_) => _controller.reverse(),
                  onTapCancel: () => _controller.reverse(),
                  customBorder: const CircleBorder(),
                  splashColor: Colors.white.withValues(alpha: 0.1),
                  highlightColor: Colors.white.withValues(alpha: 0.05),
                  child: Center(child: widget.child),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// アイコン付きグラデーションボタン
class IconGradientButton extends StatelessWidget {
  const IconGradientButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.gradient,
    this.width,
    this.height = 48.0,
    this.borderRadius = 12.0,
    this.iconSize = 20.0,
    this.spacing = 8.0,
    this.enabled = true,
  });

  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final Gradient? gradient;
  final double? width;
  final double height;
  final double borderRadius;
  final double iconSize;
  final double spacing;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GradientButton(
      onPressed: onPressed,
      gradient: gradient,
      width: width,
      height: height,
      borderRadius: borderRadius,
      enabled: enabled,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: Colors.white),
          SizedBox(width: spacing),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
