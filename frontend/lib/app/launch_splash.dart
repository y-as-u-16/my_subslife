import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:subslife/app/launch_mark.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/reduced_motion.dart';

/// OS の起動画面と同じ絵を [child] に重ね、[hold] だけ見せてから薄くして消す。
///
/// OS の起動画面は最初の描画で急に消えるため、同じ絵でつないでちらつきを防ぐ。
class LaunchSplash extends StatefulWidget {
  const LaunchSplash({required this.hold, required this.child, super.key});

  static const _minimumVisible = Duration(milliseconds: 350);
  static const _fade = Duration(milliseconds: 300);

  final Duration hold;
  final Widget child;

  /// 準備に [elapsed] かかったとき、あとどれだけ見せるか。待たせた分は足さない。
  static Duration holdAfter(Duration elapsed) =>
      elapsed >= _minimumVisible ? Duration.zero : _minimumVisible - elapsed;

  @override
  State<LaunchSplash> createState() => _LaunchSplashState();
}

class _LaunchSplashState extends State<LaunchSplash>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final fade = context.reducesMotion ? Duration.zero : LaunchSplash._fade;
    _controller = AnimationController(
      vsync: this,
      duration: widget.hold + fade,
      // 動きを減らす設定では時間が縮められ、見せる長さまで短くなってしまう。
      animationBehavior: AnimationBehavior.preserve,
    )..forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  double _opacity(AnimationController controller) {
    final total = controller.duration ?? Duration.zero;
    final fade = total - widget.hold;
    if (fade == Duration.zero) return 1;
    final elapsed = total * controller.value - widget.hold;
    return 1 - (elapsed.inMicroseconds / fade.inMicroseconds).clamp(0, 1);
  }

  Widget _layer(BuildContext context, double opacity, Widget? splash) =>
      AnnotatedRegion<SystemUiOverlayStyle>(
        // 消え始めたら、下の画面の緑に合わせて時計を白くする。
        value: opacity < 1 || Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: Opacity(opacity: opacity, child: splash),
      );

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (controller != null)
          AnimatedBuilder(
            animation: controller,
            child: ColoredBox(
              color: context.colors.background,
              child: const Center(child: LaunchMark()),
            ),
            builder: (context, splash) => controller.isCompleted
                ? const SizedBox.shrink()
                : IgnorePointer(
                    child: ExcludeSemantics(
                      child: _layer(context, _opacity(controller), splash),
                    ),
                  ),
          ),
      ],
    );
  }
}
