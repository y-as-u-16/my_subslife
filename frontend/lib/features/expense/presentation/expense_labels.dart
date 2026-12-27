import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_form_view_model.dart';

extension ExpenseCategoryLabel on ExpenseCategory {
  String label(AppLocalizations l10n) => switch (this) {
    ExpenseCategory.food => l10n.expenseCategoryFood,
    ExpenseCategory.transport => l10n.expenseCategoryTransport,
    ExpenseCategory.entertainment => l10n.expenseCategoryEntertainment,
    ExpenseCategory.shopping => l10n.expenseCategoryShopping,
    ExpenseCategory.utility => l10n.expenseCategoryUtility,
    ExpenseCategory.medical => l10n.expenseCategoryMedical,
    ExpenseCategory.education => l10n.expenseCategoryEducation,
    ExpenseCategory.subscription => l10n.expenseCategorySubscription,
    ExpenseCategory.other => l10n.expenseCategoryOther,
  };
}

extension ExpenseInputErrorLabel on ExpenseInputError {
  String label(AppLocalizations l10n) => switch (this) {
    ExpenseInputError.amountEmpty => l10n.expenseErrorAmountEmpty,
    ExpenseInputError.amountInvalid => l10n.expenseErrorAmountInvalid,
    ExpenseInputError.amountTooLarge => l10n.expenseErrorAmountTooLarge,
    ExpenseInputError.descriptionEmpty => l10n.expenseErrorDescriptionEmpty,
    ExpenseInputError.descriptionTooLong => l10n.expenseErrorDescriptionTooLong,
  };
}
