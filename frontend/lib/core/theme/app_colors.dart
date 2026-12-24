import 'package:flutter/material.dart';

/// アプリの配色。名前は色ではなく役割を表す。
///
/// 緑は「使った額」と操作、[coin] のオレンジは「サブスクの引き落とし」にだけ使う。
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.line,
    required this.text,
    required this.textMuted,
    required this.key,
    required this.onKey,
    required this.tint,
    required this.hero,
    required this.heroTile,
    required this.heroTrack,
    required this.heroArc,
    required this.heroWarning,
    required this.heroDanger,
    required this.coin,
    required this.onCoin,
    required this.danger,
    required this.onDanger,
  });

  static const light = AppColors(
    background: Color(0xFFEAF0EC),
    surface: Color(0xFFFFFFFF),
    line: Color(0xFFDFE7E2),
    text: Color(0xFF14251C),
    textMuted: Color(0xFF55655C),
    key: Color(0xFF1D5F42),
    onKey: Color(0xFFFFFFFF),
    tint: Color(0xFFDCEBE2),
    hero: Color(0xFF1D5F42),
    heroTile: Color(0x1AFFFFFF),
    heroTrack: Color(0xFF164A34),
    heroArc: Color(0xFF8BE3B3),
    heroWarning: Color(0xFFFFD766),
    heroDanger: Color(0xFFFF9C8C),
    coin: Color(0xFFFFA032),
    onCoin: Color(0xFF3A1D00),
    danger: Color(0xFFB3261E),
    onDanger: Color(0xFFFFFFFF),
  );

  static const dark = AppColors(
    background: Color(0xFF0C1410),
    surface: Color(0xFF17211C),
    line: Color(0xFF26342C),
    text: Color(0xFFEAF2ED),
    textMuted: Color(0xFF9AACA2),
    key: Color(0xFF7BD6A5),
    onKey: Color(0xFF062114),
    tint: Color(0xFF22382C),
    hero: Color(0xFF12291E),
    heroTile: Color(0x1AFFFFFF),
    heroTrack: Color(0xFF1E4030),
    heroArc: Color(0xFF7BD6A5),
    heroWarning: Color(0xFFFFD766),
    heroDanger: Color(0xFFFF9C8C),
    coin: Color(0xFFFFA032),
    onCoin: Color(0xFF3A1D00),
    danger: Color(0xFFFF9C8C),
    onDanger: Color(0xFF3B0803),
  );

  final Color background;
  final Color surface;
  final Color line;
  final Color text;
  final Color textMuted;

  /// ボタンや選択中の項目など、押せるものと強調に使う緑。
  final Color key;
  final Color onKey;

  /// アイコンの下に敷く、薄い緑。
  final Color tint;

  /// 画面の上の、緑の面。この上の文字は [onHero]。
  final Color hero;
  final Color heroTile;
  final Color heroTrack;
  final Color heroArc;
  final Color heroWarning;
  final Color heroDanger;

  final Color coin;
  final Color onCoin;
  final Color danger;
  final Color onDanger;

  Color get onHero => Colors.white;

  Color get onHeroMuted => Colors.white.withValues(alpha: 0.86);

  // 明暗の切り替えだけに使い、途中の値は要らない。
  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) => t < 0.5 ? this : other ?? this;
}

extension AppColorsOf on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
