import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// 文字・余白・標準部品の決まり。画面の側では大きさや色を書かず、ここから使う。
///
/// 書体は指定しない。iOS と Android のそれぞれで、端末の標準の書体になる。
abstract final class AppTheme {
  static final light = _build(AppColors.light, Brightness.light);
  static final dark = _build(AppColors.dark, Brightness.dark);

  static const cardRadius = BorderRadius.all(Radius.circular(22));
  static const _fieldRadius = BorderRadius.all(Radius.circular(14));
  static const _buttonSize = Size(64, 52);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: colors.key,
      brightness: brightness,
      primary: colors.key,
      onPrimary: colors.onKey,
      primaryContainer: colors.tint,
      onPrimaryContainer: colors.key,
      surface: colors.surface,
      onSurface: colors.text,
      onSurfaceVariant: colors.textMuted,
      surfaceContainerHigh: colors.surface,
      surfaceContainerHighest: colors.tint,
      error: colors.danger,
      onError: colors.onDanger,
      outline: colors.textMuted,
      outlineVariant: colors.line,
      surfaceTint: Colors.transparent,
    );
    final text = _textTheme(colors);

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      textTheme: text,
      extensions: [colors],
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: DividerThemeData(color: colors.line, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.hero,
        foregroundColor: colors.onHero,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: colors.onHero),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: _buttonSize,
          textStyle: text.titleSmall,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: _buttonSize,
          foregroundColor: colors.text,
          side: BorderSide(color: colors.textMuted),
          textStyle: text.titleSmall,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: text.titleSmall),
      ),
      inputDecorationTheme: _inputTheme(colors, text),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(borderRadius: cardRadius),
        titleTextStyle: text.titleMedium,
        contentTextStyle: text.bodyMedium?.copyWith(color: colors.textMuted),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        dragHandleColor: colors.textMuted,
        showDragHandle: true,
      ),
      navigationBarTheme: _navigationBarTheme(colors, text),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        contentTextStyle: text.bodyMedium?.copyWith(color: colors.onKey),
        shape: const RoundedRectangleBorder(borderRadius: _fieldRadius),
      ),
    );
  }

  static TextTheme _textTheme(AppColors colors) {
    TextStyle style(double size, FontWeight weight, {double? spacing}) =>
        TextStyle(
          color: colors.text,
          fontSize: size,
          fontWeight: weight,
          letterSpacing: spacing ?? 0,
        );

    return TextTheme(
      // 緑の面の、いちばん大きな金額。
      displaySmall: style(38, FontWeight.w700, spacing: -1),
      // 画面の題名。
      titleLarge: style(22, FontWeight.w700),
      // 見出しと、一覧の金額。
      titleMedium: style(17, FontWeight.w700),
      // 一覧の項目名とボタン。
      titleSmall: style(16, FontWeight.w600),
      bodyLarge: style(16, FontWeight.w400),
      bodyMedium: style(15, FontWeight.w400),
      // 補足。
      bodySmall: style(13, FontWeight.w400).copyWith(color: colors.textMuted),
      labelLarge: style(14, FontWeight.w600),
      labelSmall: style(11, FontWeight.w500),
    );
  }

  static NavigationBarThemeData _navigationBarTheme(
    AppColors colors,
    TextTheme text,
  ) {
    Color colorOf(Set<WidgetState> states) =>
        states.contains(WidgetState.selected) ? colors.key : colors.textMuted;

    return NavigationBarThemeData(
      height: 64,
      backgroundColor: colors.surface,
      indicatorColor: colors.tint,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelSmall?.copyWith(color: colorOf(states)),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(size: 24, color: colorOf(states)),
      ),
    );
  }

  static InputDecorationTheme _inputTheme(AppColors colors, TextTheme text) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: _fieldRadius,
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      hintStyle: text.bodyLarge?.copyWith(color: colors.textMuted),
      prefixIconColor: colors.textMuted,
      suffixIconColor: colors.textMuted,
      suffixStyle: text.bodyMedium?.copyWith(color: colors.textMuted),
      counterStyle: text.bodySmall,
      errorStyle: text.bodySmall?.copyWith(color: colors.danger),
      errorMaxLines: 3,
      contentPadding: const EdgeInsets.all(16),
      enabledBorder: border(colors.line),
      focusedBorder: border(colors.key, 2),
      errorBorder: border(colors.danger),
      focusedErrorBorder: border(colors.danger, 2),
    );
  }
}
