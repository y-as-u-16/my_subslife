import 'package:flutter/material.dart';

/// ニューモーフィズムデザイン用カラーパレット
/// デザイン方針：
/// - Apple風の柔らかく洗練されたデザイン
/// - ソフトシャドウによる浮き出し/へこみ効果
/// - パステルカラーで目に優しい
/// - グラスモーフィズム効果との融合
class AppColors {
  // === ベースカラー（ニューモーフィズム用） ===
  static const Color background = Color(0xFFE8EEF5);        // くすんだブルーグレー
  static const Color backgroundDark = Color(0xFF1C2536);    // ダークモード背景

  static const Color surface = Color(0xFFE8EEF5);           // 背景と同色で一体感
  static const Color surfaceDark = Color(0xFF232E42);       // ダークモードサーフェス
  static const Color surfaceVariant = Color(0xFFF0F4F8);    // わずかに明るい
  static const Color surfaceVariantDark = Color(0xFF2A3750);

  // === プライマリカラー（柔らかいインディゴ） ===
  static const Color primary = Color(0xFF6C7CE0);           // 柔らかいインディゴ
  static const Color primaryLight = Color(0xFF8B99E8);      // 明るめ
  static const Color primaryDark = Color(0xFF5166D4);       // 深め
  static const Color primaryContainer = Color(0xFFDFE3F8);  // コンテナ用

  // === セカンダリカラー（落ち着いたスレート） ===
  static const Color secondary = Color(0xFF8896AB);         // 落ち着いたスレート
  static const Color secondaryLight = Color(0xFFA4B0C2);
  static const Color secondaryDark = Color(0xFF6B7A91);
  static const Color secondaryContainer = Color(0xFFE6EAF0);

  // === アクセントカラー（柔らかいティール） ===
  static const Color accent = Color(0xFF56C9B8);            // 柔らかいティール
  static const Color accentLight = Color(0xFF7DD8CB);
  static const Color accentDark = Color(0xFF3EB3A2);
  static const Color accentContainer = Color(0xFFD8F5F0);

  // === テキストカラー ===
  static const Color textPrimary = Color(0xFF2D3748);       // 濃いスレート
  static const Color textPrimaryDark = Color(0xFFE8EEF5);
  static const Color textSecondary = Color(0xFF718096);     // 中間スレート
  static const Color textSecondaryDark = Color(0xFFA0AEC0);
  static const Color textTertiary = Color(0xFFA0AEC0);      // 薄いスレート
  static const Color textTertiaryDark = Color(0xFF718096);
  static const Color textDisabled = Color(0xFFCBD5E0);

  // === 状態色（柔らかいトーン） ===
  static const Color success = Color(0xFF68D391);           // 柔らかい緑
  static const Color successLight = Color(0xFF9AE6B4);
  static const Color successContainer = Color(0xFFDDF6E5);

  static const Color warning = Color(0xFFF6AD55);           // 柔らかいオレンジ
  static const Color warningLight = Color(0xFFFBD38D);
  static const Color warningContainer = Color(0xFFFEF3DC);

  static const Color error = Color(0xFFFC8181);             // 柔らかい赤
  static const Color errorLight = Color(0xFFFEB2B2);
  static const Color errorContainer = Color(0xFFFEE2E2);

  static const Color info = Color(0xFF63B3ED);              // 柔らかい青
  static const Color infoLight = Color(0xFF90CDF4);
  static const Color infoContainer = Color(0xFFE1F0FA);

  // === カテゴリ色（パステル調） ===
  static const Color categoryEntertainment = Color(0xFFA78BFA);  // 柔らかい紫
  static const Color categoryWork = Color(0xFF6BB5E0);           // 柔らかいスカイ
  static const Color categoryLifestyle = Color(0xFF68D391);      // 柔らかい緑
  static const Color categoryEducation = Color(0xFF63B3ED);      // 柔らかい青
  static const Color categoryHealth = Color(0xFFF687B3);         // 柔らかいピンク
  static const Color categoryFood = Color(0xFFED8936);           // 柔らかいオレンジ
  static const Color categoryTransport = Color(0xFF667EEA);      // 柔らかいインディゴ
  static const Color categoryOther = Color(0xFFA0AEC0);          // 柔らかいグレー

  // === ニューモーフィズム用シャドウ色 ===
  static const Color shadowLight = Color(0xFFFFFFFF);       // 明るい影（ハイライト）
  static const Color shadowDark = Color(0xFFC8D0DC);        // 暗い影
  static const Color shadowLightDarkMode = Color(0xFF2A3750);
  static const Color shadowDarkDarkMode = Color(0xFF0F1624);

  // === ボーダー色 ===
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderDark = Color(0xFF3A4A5E);
  static const Color borderFocus = Color(0xFF6C7CE0);

  // === オーバーレイ・グラス効果用 ===
  static const Color overlay = Color(0x40000000);
  static const Color overlayLight = Color(0x14000000);
  static const Color glassWhite = Color(0x80FFFFFF);        // グラス効果用
  static const Color glassDark = Color(0x40000000);

  // === インジケーター色 ===
  static const Color indicator = Color(0xFF6C7CE0);
  static const Color indicatorInactive = Color(0xFFCBD5E0);

  // === ニューモーフィズムシャドウ定義 ===
  /// 浮き出し効果（凸）- ライトモード
  static List<BoxShadow> get neumorphicConvex => [
    const BoxShadow(
      color: Color(0xFFFFFFFF),
      offset: Offset(-6, -6),
      blurRadius: 12,
      spreadRadius: 0,
    ),
    const BoxShadow(
      color: Color(0xFFC8D0DC),
      offset: Offset(6, 6),
      blurRadius: 12,
      spreadRadius: 0,
    ),
  ];

  /// へこみ効果（凹）- ライトモード
  static List<BoxShadow> get neumorphicConcave => [
    const BoxShadow(
      color: Color(0xFFC8D0DC),
      offset: Offset(-4, -4),
      blurRadius: 8,
      spreadRadius: 0,
    ),
    const BoxShadow(
      color: Color(0xFFFFFFFF),
      offset: Offset(4, 4),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];

  /// ソフトな浮き出し（小）
  static List<BoxShadow> get neumorphicSoft => [
    const BoxShadow(
      color: Color(0xFFFFFFFF),
      offset: Offset(-3, -3),
      blurRadius: 6,
      spreadRadius: 0,
    ),
    const BoxShadow(
      color: Color(0xFFD0D8E4),
      offset: Offset(3, 3),
      blurRadius: 6,
      spreadRadius: 0,
    ),
  ];

  /// 押された状態
  static List<BoxShadow> get neumorphicPressed => [
    BoxShadow(
      color: const Color(0xFFD0D8E4).withValues(alpha: 0.7),
      offset: const Offset(2, 2),
      blurRadius: 4,
      spreadRadius: -1,
    ),
    BoxShadow(
      color: const Color(0xFFFFFFFF).withValues(alpha: 0.7),
      offset: const Offset(-2, -2),
      blurRadius: 4,
      spreadRadius: -1,
    ),
  ];

  /// フローティングカード用
  static List<BoxShadow> get neumorphicFloat => [
    const BoxShadow(
      color: Color(0x15000000),
      offset: Offset(0, 8),
      blurRadius: 24,
      spreadRadius: 0,
    ),
    const BoxShadow(
      color: Color(0xFFFFFFFF),
      offset: Offset(-4, -4),
      blurRadius: 12,
      spreadRadius: 0,
    ),
  ];

  // === グラデーション（控えめなニューモーフィズム用） ===
  static const LinearGradient neumorphicGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEDF1F7), Color(0xFFE0E6EF)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B99E8), Color(0xFF6C7CE0)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7DD8CB), Color(0xFF56C9B8)],
  );

  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x40FFFFFF), Color(0x10FFFFFF)],
  );

  // 旧API互換用
  static List<BoxShadow> get softShadow => neumorphicSoft;
  static List<BoxShadow> get mediumShadow => neumorphicConvex;
  static List<BoxShadow> get heavyShadow => neumorphicFloat;

  // 旧グラデーション互換
  static const LinearGradient primaryLinearGradient = primaryGradient;
  static const LinearGradient secondaryLinearGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondaryLight, secondary],
  );
  static const LinearGradient accentLinearGradient = accentGradient;
}

/// カラーユーティリティ拡張
extension ColorUtilities on Color {
  /// 透明度を調整
  Color withAlpha(double alpha) {
    return withValues(alpha: alpha.clamp(0.0, 1.0));
  }

  /// 明度を調整
  Color lighten(double amount) {
    final hsl = HSLColor.fromColor(this);
    final lightness = (hsl.lightness + amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }

  /// 暗度を調整
  Color darken(double amount) {
    final hsl = HSLColor.fromColor(this);
    final lightness = (hsl.lightness - amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }
}