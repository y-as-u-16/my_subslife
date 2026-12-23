import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

extension SubscriptionCategoryStyle on SubscriptionCategory {
  Color get color => switch (this) {
    SubscriptionCategory.entertainment => AppColors.categoryEntertainment,
    SubscriptionCategory.work => AppColors.categoryWork,
    SubscriptionCategory.lifestyle => AppColors.categoryLifestyle,
    SubscriptionCategory.education => AppColors.categoryEducation,
    SubscriptionCategory.health => AppColors.categoryHealth,
    SubscriptionCategory.other => AppColors.categoryOther,
  };

  IconData get icon => switch (this) {
    SubscriptionCategory.entertainment => Icons.play_circle_outline,
    SubscriptionCategory.work => Icons.work_outline,
    SubscriptionCategory.lifestyle => Icons.home_outlined,
    SubscriptionCategory.education => Icons.school_outlined,
    SubscriptionCategory.health => Icons.favorite_outline,
    SubscriptionCategory.other => Icons.more_horiz_outlined,
  };

  /// 入力フォームで使う、塗りつぶしのアイコン。
  IconData get formIcon => switch (this) {
    SubscriptionCategory.entertainment => Icons.play_circle_rounded,
    SubscriptionCategory.work => Icons.work_rounded,
    SubscriptionCategory.lifestyle => Icons.home_rounded,
    SubscriptionCategory.education => Icons.school_rounded,
    SubscriptionCategory.health => Icons.favorite_rounded,
    SubscriptionCategory.other => Icons.more_horiz_rounded,
  };
}
