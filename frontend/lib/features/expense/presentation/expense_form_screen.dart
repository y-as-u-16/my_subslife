import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:subslife/features/expense/presentation/expense_provider.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';

/// 支出追加・編集フォーム画面
/// ニューモーフィズムデザインを適用
class ExpenseFormScreen extends StatefulWidget {
  final ExpenseEntry? expense; // null の場合は新規追加

  const ExpenseFormScreen({super.key, this.expense});

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _focusNode = FocusNode();

  // フォーム項目のコントローラー
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;

  // フォーム項目の状態
  late ExpenseCategory _selectedCategory;
  late DateTime _selectedDate;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // 編集の場合は既存の値で初期化、新規の場合はデフォルト値
    final expense = widget.expense;

    _amountController = TextEditingController(
      text: expense?.amount != null ? expense!.amount.toString() : '',
    );
    _descriptionController = TextEditingController(
      text: expense?.description ?? '',
    );

    _selectedCategory = expense?.category ?? ExpenseCategory.other;
    _selectedDate = expense?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: _buildAppBar(),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              // 金額
              _buildSectionTitle('金額'),
              const SizedBox(height: 8),
              _buildAmountField(),
              const SizedBox(height: 24),

              // 説明
              _buildSectionTitle('説明'),
              const SizedBox(height: 8),
              _buildDescriptionField(),
              const SizedBox(height: 24),

              // カテゴリ
              _buildSectionTitle('カテゴリ'),
              const SizedBox(height: 8),
              _buildCategoryField(),
              const SizedBox(height: 24),

              // 日時
              _buildSectionTitle('日時'),
              const SizedBox(height: 8),
              _buildDateField(),
              const SizedBox(height: 40),

              // 保存ボタン
              _buildSaveButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// ニューモーフィズムスタイルのAppBar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: NeumorphicIconButton(
          icon: Icons.arrow_back_rounded,
          onPressed: () => Navigator.of(context).pop(),
          size: 40,
        ),
      ),
      title: Text(
        widget.expense == null ? '支出追加' : '支出編集',
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
      centerTitle: true,
    );
  }

  /// セクションタイトル
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }

  /// 金額入力フィールド
  Widget _buildAmountField() {
    return _NeumorphicTextFormField(
      controller: _amountController,
      focusNode: _focusNode,
      hintText: '1000',
      prefixIcon: Icons.currency_yen_rounded,
      suffixText: '円',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '金額を入力してください';
        }
        final amount = double.tryParse(value);
        if (amount == null || amount <= 0) {
          return '正しい金額を入力してください';
        }
        if (amount > 10000000) {
          return '金額は1,000万円以下で入力してください';
        }
        return null;
      },
      textInputAction: TextInputAction.next,
    );
  }

  /// 説明入力フィールド
  Widget _buildDescriptionField() {
    return _NeumorphicTextFormField(
      controller: _descriptionController,
      hintText: '何に使ったかを入力してください',
      prefixIcon: Icons.description_rounded,
      maxLength: 100,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '説明を入力してください';
        }
        if (value.trim().length > 100) {
          return '説明は100文字以内で入力してください';
        }
        return null;
      },
      textInputAction: TextInputAction.next,
    );
  }

  /// カテゴリ選択フィールド
  Widget _buildCategoryField() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: ExpenseCategory.values.map((category) {
        final isSelected = _selectedCategory == category;
        return _buildNeumorphicCategoryChip(
          category: category,
          isSelected: isSelected,
          onTap: () => setState(() => _selectedCategory = category),
        );
      }).toList(),
    );
  }

  /// ニューモーフィズムカテゴリチップ
  Widget _buildNeumorphicCategoryChip({
    required ExpenseCategory category,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = _getCategoryColor(category);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isSelected
              ? AppColors.neumorphicPressed
              : AppColors.neumorphicSoft,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getCategoryIcon(category),
              size: 18,
              color: isSelected ? Colors.white : color,
            ),
            const SizedBox(width: 6),
            Text(
              category.displayName,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 日時選択フィールド
  Widget _buildDateField() {
    return GestureDetector(
      onTap: _selectDateTime,
      child: NeumorphicContainer(
        type: NeumorphicType.concave,
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            const Icon(
              Icons.access_time_rounded,
              color: AppColors.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Text(
              DateFormat('yyyy年M月d日 HH:mm').format(_selectedDate),
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  /// 保存ボタン
  Widget _buildSaveButton() {
    return NeumorphicButton(
      onPressed: _isLoading ? null : _saveExpense,
      gradient: AppColors.primaryGradient,
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: _isLoading
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.expense == null
                      ? Icons.add_rounded
                      : Icons.check_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.expense == null ? '追加する' : '更新する',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
    );
  }

  /// 日時選択
  Future<void> _selectDateTime() async {
    // 日付選択
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      locale: const Locale('ja', 'JP'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.background,
              onSurface: AppColors.textPrimary,
              surfaceContainerHighest: AppColors.background,
            ),
            datePickerTheme: DatePickerThemeData(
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
              todayBorder: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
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
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: AppColors.background,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null) return;

    if (!mounted) return;

    // 時刻選択
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.background,
              onSurface: AppColors.textPrimary,
              surfaceContainerHighest: AppColors.background,
            ),
            timePickerTheme: TimePickerThemeData(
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 8,
              cancelButtonStyle: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
              ),
              confirmButtonStyle: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: AppColors.background,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      setState(() {
        _selectedDate = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
      });
    } else {
      setState(() {
        _selectedDate = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  /// 支出保存
  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final provider = context.read<ExpenseProvider>();

      if (widget.expense == null) {
        // 新規作成の場合はproviderのaddExpenseメソッドを使用
        await provider.addExpense(
          amount: double.parse(_amountController.text),
          category: _selectedCategory,
          description: _descriptionController.text.trim(),
          date: _selectedDate,
        );
      } else {
        // 更新の場合は既存のエントリをコピーして更新
        final updatedExpense = widget.expense!.copyWith(
          amount: double.parse(_amountController.text),
          category: _selectedCategory,
          description: _descriptionController.text.trim(),
          date: _selectedDate,
        );
        await provider.updateExpense(updatedExpense);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.expense == null ? '支出を追加しました' : '支出を更新しました'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('エラーが発生しました: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// カテゴリ色を取得
  Color _getCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return AppColors.categoryFood;
      case ExpenseCategory.transport:
        return AppColors.categoryTransport;
      case ExpenseCategory.entertainment:
        return AppColors.categoryEntertainment;
      case ExpenseCategory.utility:
        return AppColors.categoryLifestyle;
      case ExpenseCategory.medical:
        return AppColors.categoryHealth;
      case ExpenseCategory.shopping:
        return const Color(0xFFA855F7); // 紫
      case ExpenseCategory.education:
        return AppColors.categoryEducation;
      case ExpenseCategory.subscription:
        return AppColors.primary;
      case ExpenseCategory.other:
        return AppColors.categoryOther;
    }
  }

  /// カテゴリアイコンを取得
  IconData _getCategoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return Icons.restaurant_rounded;
      case ExpenseCategory.transport:
        return Icons.directions_car_rounded;
      case ExpenseCategory.entertainment:
        return Icons.movie_rounded;
      case ExpenseCategory.utility:
        return Icons.home_rounded;
      case ExpenseCategory.medical:
        return Icons.local_hospital_rounded;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag_rounded;
      case ExpenseCategory.education:
        return Icons.school_rounded;
      case ExpenseCategory.subscription:
        return Icons.subscriptions_rounded;
      case ExpenseCategory.other:
        return Icons.more_horiz_rounded;
    }
  }
}

/// ニューモーフィズムスタイルのテキストフォームフィールド
class _NeumorphicTextFormField extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final IconData? prefixIcon;
  final String? suffixText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final int? maxLength;

  const _NeumorphicTextFormField({
    this.controller,
    this.focusNode,
    this.hintText,
    this.prefixIcon,
    this.suffixText,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.textInputAction,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.neumorphicConcave,
      ),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        textInputAction: textInputAction,
        maxLines: 1,
        maxLength: maxLength,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            color: AppColors.textTertiary,
            fontSize: 15,
          ),
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, color: AppColors.textSecondary, size: 22)
              : null,
          suffixText: suffixText,
          suffixStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          counterStyle: const TextStyle(
            color: AppColors.textTertiary,
            fontSize: 12,
          ),
          errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
        ),
      ),
    );
  }
}
