import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/app_layout.dart';
import 'package:subslife/core/widgets/error_view.dart';
import 'package:subslife/core/widgets/loading_view.dart';

/// 上に緑の面、その下に中身を並べる、画面の共通の形。
///
/// 題名とボタンは、スクロールしても上に残る。
class HeroScaffold extends StatelessWidget {
  const HeroScaffold({
    required this.title,
    required this.hero,
    required this.slivers,
    this.actions = const [],
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    super.key,
  });

  static const _toolbarHeight = 60.0;
  static const _actionGap = 10.0;
  static const _cornerRadius = 32.0;
  static const _corners = BorderRadius.vertical(
    bottom: Radius.circular(_cornerRadius),
  );

  final String title;

  /// 緑の面に置く、その画面でいちばん大事な数字。
  final Widget hero;

  /// 緑の面の下に並べるもの。左右の余白はこちらで付ける。
  final List<Widget> slivers;

  final List<Widget> actions;

  /// true の間は、中身の代わりに読み込み中と出す。
  final bool isLoading;

  /// ある間は、中身の代わりに出す。
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final gutter = context.gutter;
    final canPop = ModalRoute.canPopOf(context) ?? false;
    return Scaffold(
      body: CustomScrollView(
        primary: false,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            shape: const RoundedRectangleBorder(borderRadius: _corners),
            toolbarHeight: _toolbarHeight,
            automaticallyImplyLeading: false,
            leading: canPop ? const BackButton() : null,
            titleSpacing: canPop ? 0 : gutter,
            title: FittedBox(fit: BoxFit.scaleDown, child: Text(title)),
            actionsPadding: EdgeInsets.only(right: gutter),
            actions: [
              for (final action in actions)
                Padding(
                  padding: const EdgeInsets.only(left: _actionGap),
                  child: action,
                ),
            ],
          ),
          ..._buildBody(context, gutter),
        ],
      ),
    );
  }

  List<Widget> _buildBody(BuildContext context, double gutter) {
    final errorMessage = this.errorMessage;
    if (isLoading) {
      return const [
        SliverFillRemaining(hasScrollBody: false, child: LoadingView()),
      ];
    }
    if (errorMessage != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorView(message: errorMessage, onRetry: onRetry),
        ),
      ];
    }
    return [
      SliverToBoxAdapter(
        child: _HeroPanel(gutter: gutter, child: hero),
      ),
      for (final sliver in slivers)
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          sliver: sliver,
        ),
      const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
    ];
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.gutter, required this.child});

  final double gutter;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      // 題名の帯の丸い角の下まで伸ばす。離れていると、スクロールの途中で角に段差が見える。
      Positioned.fill(
        top: -HeroScaffold._cornerRadius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.hero,
            borderRadius: HeroScaffold._corners,
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(gutter + 4, 4, gutter + 4, 24),
        child: child,
      ),
    ],
  );
}

/// 緑の面に置く、小さな項目名と大きな金額。
class HeroFigure extends StatelessWidget {
  const HeroFigure({required this.label, required this.value, super.key});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.heroLabelStyle),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: value,
        ),
      ],
    ),
  );
}

extension HeroTextStyles on BuildContext {
  /// 緑の面でいちばん大きな金額の文字。
  TextStyle? get heroValueStyle =>
      Theme.of(this).textTheme.displaySmall?.copyWith(color: colors.onHero);

  TextStyle? get heroLabelStyle =>
      Theme.of(this).textTheme.bodySmall?.copyWith(color: colors.onHeroMuted);
}
