import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:subslife/features/subscription/presentation/subscription_provider.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';

/// サブスクリプション追加・編集フォーム画面
/// ニューモーフィズムデザインを適用
class SubscriptionFormScreen extends StatefulWidget {
  final Subscription? subscription; // null の場合は新規追加

  const SubscriptionFormScreen({super.key, this.subscription});

  @override
  State<SubscriptionFormScreen> createState() => _SubscriptionFormScreenState();
}

class _SubscriptionFormScreenState extends State<SubscriptionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _focusNode = FocusNode();

  // フォーム項目のコントローラー
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _memoController;

  // フォーム項目の状態
  late SubscriptionCategory _selectedCategory;
  late BillingCycle _selectedBillingCycle;
  late DateTime _startDate;
  late SubscriptionStatus _selectedStatus;
  late final TextEditingController _customCycleDaysController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // 編集の場合は既存の値で初期化、新規の場合はデフォルト値
    final sub = widget.subscription;

    _nameController = TextEditingController(text: sub?.name ?? '');
    _priceController = TextEditingController(
      text: sub?.price != null ? sub!.price.toString() : '',
    );
    _memoController = TextEditingController(text: sub?.memo ?? '');

    _selectedCategory = sub?.category ?? SubscriptionCategory.entertainment;
    _selectedBillingCycle = sub?.billingCycle ?? BillingCycle.monthly;
    _startDate = sub?.startDate ?? DateTime.now();
    _selectedStatus = sub?.status ?? SubscriptionStatus.active;
    _customCycleDaysController = TextEditingController(
      text: sub?.customCycleDays?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _memoController.dispose();
    _customCycleDaysController.dispose();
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
              // サービス名
              _buildSectionTitle('サービス名'),
              const SizedBox(height: 8),
              _buildNameField(),
              const SizedBox(height: 24),

              // 料金
              _buildSectionTitle('料金'),
              const SizedBox(height: 8),
              _buildPriceField(),
              const SizedBox(height: 24),

              // 支払い周期
              _buildSectionTitle('支払い周期'),
              const SizedBox(height: 8),
              _buildBillingCycleField(),
              const SizedBox(height: 24),

              // カテゴリ
              _buildSectionTitle('カテゴリ'),
              const SizedBox(height: 8),
              _buildCategoryField(),
              const SizedBox(height: 24),

              // 契約開始日
              _buildSectionTitle('契約開始日'),
              const SizedBox(height: 8),
              _buildStartDateField(),
              const SizedBox(height: 24),

              // ステータス
              _buildSectionTitle('ステータス'),
              const SizedBox(height: 8),
              _buildStatusField(),
              const SizedBox(height: 24),

              // メモ
              _buildSectionTitle('メモ（任意）'),
              const SizedBox(height: 8),
              _buildMemoField(),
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
        widget.subscription == null ? 'サブスク追加' : 'サブスク編集',
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
      centerTitle: true,
      actions: [
        if (widget.subscription != null)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: NeumorphicIconButton(
              icon: Icons.delete_outline_rounded,
              onPressed: _showDeleteConfirmation,
              size: 40,
              iconColor: AppColors.error,
            ),
          ),
      ],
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

  /// サービス名入力フィールド
  Widget _buildNameField() {
    return _NeumorphicTextFormField(
      controller: _nameController,
      focusNode: _focusNode,
      hintText: 'Netflix, Spotify など',
      prefixIcon: Icons.subscriptions_rounded,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'サービス名を入力してください';
        }
        if (value.trim().length > 50) {
          return 'サービス名は50文字以内で入力してください';
        }
        return null;
      },
      textInputAction: TextInputAction.next,
    );
  }

  /// 料金入力フィールド
  Widget _buildPriceField() {
    return _NeumorphicTextFormField(
      controller: _priceController,
      hintText: '1000',
      prefixIcon: Icons.currency_yen_rounded,
      suffixText: '円',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '料金を入力してください';
        }
        final price = double.tryParse(value);
        if (price == null || price <= 0) {
          return '正しい料金を入力してください';
        }
        if (price > 1000000) {
          return '料金は100万円以下で入力してください';
        }
        return null;
      },
      textInputAction: TextInputAction.next,
    );
  }

  /// 支払い周期選択フィールド
  Widget _buildBillingCycleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: BillingCycle.values.map((cycle) {
            final isSelected = _selectedBillingCycle == cycle;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: cycle != BillingCycle.values.last ? 12 : 0,
                ),
                child: _buildNeumorphicChip(
                  label: cycle.displayName,
                  isSelected: isSelected,
                  onTap: () => setState(() => _selectedBillingCycle = cycle),
                ),
              ),
            );
          }).toList(),
        ),
        // カスタム周期選択時に日数入力フィールドを表示
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: _selectedBillingCycle == BillingCycle.custom
              ? Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: _buildCustomCycleDaysField(),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  /// カスタム周期の日数入力フィールド
  Widget _buildCustomCycleDaysField() {
    return _NeumorphicTextFormField(
      controller: _customCycleDaysController,
      hintText: '周期の日数を入力（例: 14）',
      prefixIcon: Icons.repeat_rounded,
      suffixText: '日ごと',
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      validator: (value) {
        if (_selectedBillingCycle != BillingCycle.custom) {
          return null;
        }
        if (value == null || value.trim().isEmpty) {
          return '周期の日数を入力してください';
        }
        final days = int.tryParse(value);
        if (days == null || days < 1) {
          return '1日以上の日数を入力してください';
        }
        if (days > 365) {
          return '365日以下で入力してください';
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
      children: SubscriptionCategory.values.map((category) {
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
    required SubscriptionCategory category,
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

  /// 契約開始日選択フィールド
  Widget _buildStartDateField() {
    return GestureDetector(
      onTap: _selectStartDate,
      child: NeumorphicContainer(
        type: NeumorphicType.concave,
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              color: AppColors.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Text(
              DateFormat('yyyy年M月d日').format(_startDate),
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

  /// ステータス選択フィールド
  Widget _buildStatusField() {
    return Row(
      children: SubscriptionStatus.values.map((status) {
        final isSelected = _selectedStatus == status;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: status != SubscriptionStatus.values.last ? 12 : 0,
            ),
            child: _buildNeumorphicStatusChip(
              status: status,
              isSelected: isSelected,
              onTap: () => setState(() => _selectedStatus = status),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// ニューモーフィズムステータスチップ
  Widget _buildNeumorphicStatusChip({
    required SubscriptionStatus status,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = _getStatusColor(status);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isSelected
              ? AppColors.neumorphicPressed
              : AppColors.neumorphicSoft,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getStatusIcon(status),
                size: 16,
                color: isSelected ? Colors.white : color,
              ),
              const SizedBox(width: 4),
              Text(
                status.displayName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// メモ入力フィールド
  Widget _buildMemoField() {
    return _NeumorphicTextFormField(
      controller: _memoController,
      hintText: '特記事項があれば入力してください',
      prefixIcon: Icons.note_rounded,
      maxLines: 3,
      maxLength: 200,
      textInputAction: TextInputAction.done,
    );
  }

  /// 保存ボタン
  Widget _buildSaveButton() {
    return NeumorphicButton(
      onPressed: _isLoading ? null : _saveSubscription,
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
                  widget.subscription == null
                      ? Icons.add_rounded
                      : Icons.check_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.subscription == null ? '追加する' : '更新する',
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

  /// ニューモーフィズムチップ（汎用）
  Widget _buildNeumorphicChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isSelected
              ? AppColors.neumorphicPressed
              : AppColors.neumorphicSoft,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  /// 契約開始日選択
  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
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
              rangePickerShadowColor: AppColors.shadowDark,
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
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  /// サブスクリプション保存
  Future<void> _saveSubscription() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // カスタム周期の日数を取得
      final customDays = _selectedBillingCycle == BillingCycle.custom
          ? int.tryParse(_customCycleDaysController.text)
          : null;

      final subscription = Subscription(
        id: widget.subscription?.id ?? '',
        name: _nameController.text.trim(),
        price: double.parse(_priceController.text),
        currency: 'JPY',
        billingCycle: _selectedBillingCycle,
        customCycleDays: customDays,
        startDate: _startDate,
        nextBillingDate: _calculateNextBillingDate(
          _startDate,
          _selectedBillingCycle,
          customDays,
        ),
        category: _selectedCategory,
        status: _selectedStatus,
        memo: _memoController.text.trim().isEmpty
            ? null
            : _memoController.text.trim(),
        createdAt: widget.subscription?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final provider = context.read<SubscriptionProvider>();

      if (widget.subscription == null) {
        await provider.addSubscription(subscription);
      } else {
        await provider.updateSubscription(subscription);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.subscription == null
                  ? 'サブスクリプションを追加しました'
                  : 'サブスクリプションを更新しました',
            ),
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

  /// 削除確認ダイアログ
  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '削除確認',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          '${widget.subscription!.name} を削除しますか？\nこの操作は取り消せません。',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'キャンセル',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteSubscription();
            },
            child: const Text(
              '削除',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// サブスクリプション削除
  Future<void> _deleteSubscription() async {
    try {
      await context.read<SubscriptionProvider>().deleteSubscription(
        widget.subscription!.id,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('サブスクリプションを削除しました'),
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
            content: Text('削除に失敗しました: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  /// 次回請求日を計算
  DateTime _calculateNextBillingDate(
    DateTime startDate,
    BillingCycle cycle, [
    int? customCycleDays,
  ]) {
    final now = DateTime.now();
    DateTime nextBilling = startDate;

    switch (cycle) {
      case BillingCycle.monthly:
        while (nextBilling.isBefore(now)) {
          nextBilling = DateTime(
            nextBilling.year,
            nextBilling.month + 1,
            nextBilling.day,
          );
        }
        break;
      case BillingCycle.yearly:
        while (nextBilling.isBefore(now)) {
          nextBilling = DateTime(
            nextBilling.year + 1,
            nextBilling.month,
            nextBilling.day,
          );
        }
        break;
      case BillingCycle.custom:
        // カスタム周期の場合
        if (customCycleDays != null && customCycleDays > 0) {
          while (nextBilling.isBefore(now)) {
            nextBilling = nextBilling.add(Duration(days: customCycleDays));
          }
        }
        break;
    }

    return nextBilling;
  }

  /// カテゴリ色を取得
  Color _getCategoryColor(SubscriptionCategory category) {
    switch (category) {
      case SubscriptionCategory.entertainment:
        return AppColors.categoryEntertainment;
      case SubscriptionCategory.work:
        return AppColors.categoryWork;
      case SubscriptionCategory.lifestyle:
        return AppColors.categoryLifestyle;
      case SubscriptionCategory.education:
        return AppColors.categoryEducation;
      case SubscriptionCategory.health:
        return AppColors.categoryHealth;
      case SubscriptionCategory.other:
        return AppColors.categoryOther;
    }
  }

  /// カテゴリアイコンを取得
  IconData _getCategoryIcon(SubscriptionCategory category) {
    switch (category) {
      case SubscriptionCategory.entertainment:
        return Icons.play_circle_rounded;
      case SubscriptionCategory.work:
        return Icons.work_rounded;
      case SubscriptionCategory.lifestyle:
        return Icons.home_rounded;
      case SubscriptionCategory.education:
        return Icons.school_rounded;
      case SubscriptionCategory.health:
        return Icons.favorite_rounded;
      case SubscriptionCategory.other:
        return Icons.more_horiz_rounded;
    }
  }

  /// ステータス色を取得
  Color _getStatusColor(SubscriptionStatus status) {
    switch (status) {
      case SubscriptionStatus.active:
        return AppColors.success;
      case SubscriptionStatus.cancelled:
        return AppColors.textTertiary;
      case SubscriptionStatus.trial:
        return AppColors.accent;
    }
  }

  /// ステータスアイコンを取得
  IconData _getStatusIcon(SubscriptionStatus status) {
    switch (status) {
      case SubscriptionStatus.active:
        return Icons.check_circle_rounded;
      case SubscriptionStatus.cancelled:
        return Icons.cancel_rounded;
      case SubscriptionStatus.trial:
        return Icons.access_time_rounded;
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
  final int maxLines;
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
    this.maxLines = 1,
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
        maxLines: maxLines,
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
