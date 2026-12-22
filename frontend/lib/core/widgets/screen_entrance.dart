import 'package:flutter/material.dart';

/// 画面を開いたときに、中身を浮かび上がらせる。
///
/// 動きは画面を開いた時点で始まる。読み込みが長引いた分だけ、途中から見える。
class ScreenEntrance extends StatefulWidget {
  const ScreenEntrance({
    required this.fadeDuration,
    required this.builder,
    this.slideDuration,
    this.placeholder,
    super.key,
  });

  final Duration fadeDuration;

  /// 渡したときだけ、少し下から動かす。
  final Duration? slideDuration;

  /// 読み込み中やエラーの表示。ある間は [builder] の代わりにそのまま出す。
  final Widget? placeholder;

  final WidgetBuilder builder;

  @override
  State<ScreenEntrance> createState() => _ScreenEntranceState();
}

class _ScreenEntranceState extends State<ScreenEntrance>
    with TickerProviderStateMixin {
  static const _slideFrom = Offset(0, 0.1);

  late final AnimationController _fade = AnimationController(
    duration: widget.fadeDuration,
    vsync: this,
  );
  late final AnimationController _slide = AnimationController(
    duration: widget.slideDuration ?? Duration.zero,
    vsync: this,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _fade,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _position = _slide.drive(
    Tween(
      begin: _slideFrom,
      end: Offset.zero,
    ).chain(CurveTween(curve: Curves.easeOutCubic)),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fade.forward();
      if (widget.slideDuration != null) _slide.forward();
    });
  }

  @override
  void dispose() {
    _fade.dispose();
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = widget.placeholder;
    if (placeholder != null) return placeholder;

    final content = widget.builder(context);
    return FadeTransition(
      opacity: _opacity,
      child: widget.slideDuration == null
          ? content
          : SlideTransition(position: _position, child: content),
    );
  }
}
