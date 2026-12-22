import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// 日付と時刻の選択画面を、アプリの配色に合わせる。
class PickerTheme extends StatelessWidget {
  const PickerTheme({required this.child, super.key});

  final Widget child;

  /// [showDatePicker] と [showTimePicker] の builder に渡す。
  static Widget wrap(BuildContext context, Widget? child) =>
      PickerTheme(child: child ?? const SizedBox.shrink());

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        surface: AppColors.background,
        onSurface: AppColors.textPrimary,
        surfaceContainerHighest: AppColors.background,
      ),
      datePickerTheme: _datePickerTheme,
      timePickerTheme: _timePickerTheme,
      dialogTheme: const DialogThemeData(backgroundColor: AppColors.background),
    ),
    child: child,
  );

  static final _datePickerTheme = DatePickerThemeData(
    backgroundColor: AppColors.background,
    headerBackgroundColor: AppColors.primary,
    headerForegroundColor: Colors.white,
    headerHeadlineStyle: const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    ),
    dayStyle: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
    ),
    weekdayStyle: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
    ),
    yearStyle: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
    ),
    dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.primary;
      }
      return Colors.transparent;
    }),
    dayForegroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return Colors.white;
      }
      if (states.contains(WidgetState.disabled)) {
        return AppColors.textTertiary;
      }
      return AppColors.textPrimary;
    }),
    todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.primary;
      }
      return Colors.transparent;
    }),
    todayForegroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return Colors.white;
      }
      return AppColors.primary;
    }),
    todayBorder: const BorderSide(color: AppColors.primary, width: 1.5),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    dayOverlayColor: WidgetStateProperty.all(
      AppColors.primary.withValues(alpha: 0.1),
    ),
    surfaceTintColor: Colors.transparent,
    shadowColor: AppColors.shadowDark.withValues(alpha: 0.15),
    elevation: 8,
    cancelButtonStyle: TextButton.styleFrom(
      foregroundColor: AppColors.textSecondary,
    ),
    confirmButtonStyle: TextButton.styleFrom(
      foregroundColor: AppColors.primary,
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
  );
  static final _timePickerTheme = TimePickerThemeData(
    backgroundColor: AppColors.background,
    hourMinuteColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.primary.withValues(alpha: 0.2);
      }
      return AppColors.surface;
    }),
    hourMinuteTextColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.primary;
      }
      return AppColors.textPrimary;
    }),
    dialBackgroundColor: AppColors.surface,
    dialHandColor: AppColors.primary,
    dialTextColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return Colors.white;
      }
      return AppColors.textPrimary;
    }),
    entryModeIconColor: AppColors.textSecondary,
    helpTextStyle: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    elevation: 8,
    cancelButtonStyle: TextButton.styleFrom(
      foregroundColor: AppColors.textSecondary,
    ),
    confirmButtonStyle: TextButton.styleFrom(
      foregroundColor: AppColors.primary,
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
  );
}
