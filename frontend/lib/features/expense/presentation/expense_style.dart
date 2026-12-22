import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';

extension ExpenseCategoryStyle on ExpenseCategory {
  Color get color => switch (this) {
    ExpenseCategory.food => AppColors.categoryFood,
    ExpenseCategory.transport => AppColors.categoryTransport,
    ExpenseCategory.entertainment => AppColors.categoryEntertainment,
    ExpenseCategory.utility => AppColors.categoryHealth,
    ExpenseCategory.medical => AppColors.categoryHealth,
    ExpenseCategory.shopping => AppColors.categoryOther,
    ExpenseCategory.education => AppColors.categoryEducation,
    ExpenseCategory.subscription => AppColors.primary,
    ExpenseCategory.other => AppColors.categoryOther,
  };

  IconData get icon => switch (this) {
    ExpenseCategory.food => Icons.restaurant_outlined,
    ExpenseCategory.transport => Icons.directions_car_outlined,
    ExpenseCategory.entertainment => Icons.movie_outlined,
    ExpenseCategory.utility => Icons.flash_on_outlined,
    ExpenseCategory.medical => Icons.local_hospital_outlined,
    ExpenseCategory.shopping => Icons.shopping_bag_outlined,
    ExpenseCategory.education => Icons.school_outlined,
    ExpenseCategory.subscription => Icons.subscriptions_outlined,
    ExpenseCategory.other => Icons.more_horiz_outlined,
  };

  /// 入力フォームで使う色。公共料金と買い物だけ、一覧の色と違う。
  Color get formColor => switch (this) {
    ExpenseCategory.utility => AppColors.categoryLifestyle,
    ExpenseCategory.shopping => const Color(0xFFA855F7),
    _ => color,
  };

  /// 入力フォームで使う、塗りつぶしのアイコン。
  IconData get formIcon => switch (this) {
    ExpenseCategory.food => Icons.restaurant_rounded,
    ExpenseCategory.transport => Icons.directions_car_rounded,
    ExpenseCategory.entertainment => Icons.movie_rounded,
    ExpenseCategory.utility => Icons.home_rounded,
    ExpenseCategory.medical => Icons.local_hospital_rounded,
    ExpenseCategory.shopping => Icons.shopping_bag_rounded,
    ExpenseCategory.education => Icons.school_rounded,
    ExpenseCategory.subscription => Icons.subscriptions_rounded,
    ExpenseCategory.other => Icons.more_horiz_rounded,
  };
}
