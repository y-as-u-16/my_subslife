import 'package:flutter/material.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

extension SubscriptionCategoryStyle on SubscriptionCategory {
  IconData get icon => switch (this) {
    SubscriptionCategory.entertainment => Icons.play_circle_outline,
    SubscriptionCategory.work => Icons.work_outline,
    SubscriptionCategory.lifestyle => Icons.home_outlined,
    SubscriptionCategory.education => Icons.school_outlined,
    SubscriptionCategory.health => Icons.favorite_outline,
    SubscriptionCategory.other => Icons.more_horiz_outlined,
  };
}
