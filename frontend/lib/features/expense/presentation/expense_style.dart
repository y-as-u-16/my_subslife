import 'package:flutter/material.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';

extension ExpenseCategoryStyle on ExpenseCategory {
  IconData get icon => switch (this) {
    ExpenseCategory.food => Icons.restaurant_outlined,
    ExpenseCategory.transport => Icons.directions_car_outlined,
    ExpenseCategory.entertainment => Icons.movie_outlined,
    ExpenseCategory.utility => Icons.flash_on_outlined,
    ExpenseCategory.medical => Icons.local_hospital_outlined,
    ExpenseCategory.shopping => Icons.shopping_bag_outlined,
    ExpenseCategory.education => Icons.school_outlined,
    ExpenseCategory.subscription => Icons.autorenew_outlined,
    ExpenseCategory.other => Icons.more_horiz_outlined,
  };
}
