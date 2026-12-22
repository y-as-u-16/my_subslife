import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:ui';
import 'package:subslife/features/subscription/presentation/subscription_provider.dart';
import 'package:subslife/features/expense/presentation/expense_provider.dart';
import 'package:subslife/features/budget/presentation/budget_provider.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/features/budget/presentation/budget_settings_screen.dart';

/// ニューモーフィズムデザインのホーム画面
/// デザインコンセプト:
/// - Apple風の柔らかく洗練されたUI
/// - ソフトシャドウによる浮き出し/へこみ効果
/// - パステルカラーで目に優しい
/// - グラスモーフィズム効果との融合
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final NumberFormat _currencyFormat = NumberFormat('#,###');
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initializeAnimations();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubscriptionProvider>().initialize();
      context.read<ExpenseProvider>().initialize();
      context.read<BudgetProvider>().initialize();
      _startAnimations();
    });
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );
  }

  void _startAnimations() {
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ステータスバーを暗い色に
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer3<SubscriptionProvider, ExpenseProvider, BudgetProvider>(
        builder:
            (
              context,
              subscriptionProvider,
              expenseProvider,
              budgetProvider,
              child,
            ) {
              if (subscriptionProvider.isLoading ||
                  expenseProvider.isLoading ||
                  budgetProvider.isLoading) {
                return _buildLoadingState();
              }

              final totalAmount =
                  subscriptionProvider.totalMonthlyAmount +
                  expenseProvider.monthlyTotal;

              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // ヘッダー
                      SliverToBoxAdapter(
                        child: _buildHeader(
                          totalAmount,
                          budgetProvider,
                          subscriptionProvider,
                          expenseProvider,
                        ),
                      ),

                      // メインコンテンツ
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 24),

                              // 統計カード
                              _buildStatsSection(
                                subscriptionProvider,
                                expenseProvider,
                              ),

                              const SizedBox(height: 32),

                              // 今週の予定
                              _buildScheduleSection(subscriptionProvider),

                              const SizedBox(height: 32),

                              // カテゴリ別
                              _buildCategorySection(expenseProvider),

                              const SizedBox(height: 32),

                              // 最近のアクティビティ
                              _buildRecentSection(expenseProvider),

                              const SizedBox(height: 100),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  /// ヘッダーセクション
  Widget _buildHeader(
    double totalAmount,
    BudgetProvider budgetProvider,
    SubscriptionProvider subscriptionProvider,
    ExpenseProvider expenseProvider,
  ) {
    final progress = budgetProvider.getBudgetProgress(totalAmount);
    final isWarning = budgetProvider.isWarningLevel(totalAmount);
    final isOverBudget = budgetProvider.isOverBudget(totalAmount);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 上部ナビゲーション
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'SubsLife',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                NeumorphicIconButton(
                  icon: Icons.settings_outlined,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BudgetSettingsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 32),

            // メイン金額カード
            NeumorphicContainer(
              padding: const EdgeInsets.all(28),
              borderRadius: 28,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '今月の合計支出',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isOverBudget
                              ? AppColors.errorContainer
                              : isWarning
                              ? AppColors.warningContainer
                              : AppColors.successContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isOverBudget
                              ? '予算超過'
                              : isWarning
                              ? '注意'
                              : '順調',
                          style: TextStyle(
                            color: isOverBudget
                                ? AppColors.error
                                : isWarning
                                ? AppColors.warning
                                : AppColors.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        '¥',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _currencyFormat.format(totalAmount.round()),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // プログレスバー
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '予算の ${(progress * 100).round()}%',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '/ ¥${_currencyFormat.format(budgetProvider.monthlyBudget.round())}',
                            style: const TextStyle(
                              color: AppColors.textTertiary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      NeumorphicProgressBar(
                        progress: progress,
                        height: 10,
                        progressColor: isOverBudget
                            ? AppColors.error
                            : isWarning
                            ? AppColors.warning
                            : AppColors.primary,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ミニ統計
                  Row(
                    children: [
                      Expanded(
                        child: _buildMiniStat(
                          '${subscriptionProvider.activeSubscriptions.length}',
                          'サブスク',
                          Icons.subscriptions_outlined,
                          AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildMiniStat(
                          '${expenseProvider.monthlyExpenses.length}',
                          '支出記録',
                          Icons.receipt_outlined,
                          AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return NeumorphicContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      type: NeumorphicType.flat,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 統計セクション
  Widget _buildStatsSection(
    SubscriptionProvider subscriptionProvider,
    ExpenseProvider expenseProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '概要',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                title: '月額サブスク',
                value:
                    '¥${_currencyFormat.format(subscriptionProvider.totalMonthlyAmount.round())}',
                icon: Icons.subscriptions_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                title: '手入力支出',
                value:
                    '¥${_currencyFormat.format(expenseProvider.monthlyTotal.round())}',
                icon: Icons.receipt_long_outlined,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        NeumorphicCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.trending_up_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '年間予想',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '¥${_currencyFormat.format(subscriptionProvider.totalYearlyAmount.round())}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.textTertiary,
                size: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return NeumorphicCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  /// 今週のスケジュールセクション
  Widget _buildScheduleSection(SubscriptionProvider provider) {
    final now = DateTime.now();
    final oneWeekLater = now.add(const Duration(days: 7));

    final upcomingSubscriptions =
        provider.activeSubscriptions
            .where(
              (sub) =>
                  sub.nextBillingDate.isAfter(now) &&
                  sub.nextBillingDate.isBefore(oneWeekLater),
            )
            .toList()
          ..sort((a, b) => a.nextBillingDate.compareTo(b.nextBillingDate));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '今週の予定',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${upcomingSubscriptions.length}件',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (upcomingSubscriptions.isEmpty)
          NeumorphicContainer(
            padding: const EdgeInsets.all(32),
            borderRadius: 20,
            type: NeumorphicType.concave,
            child: Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.successContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.success,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '今週の支払予定はありません',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...upcomingSubscriptions.take(4).map((sub) {
            final daysUntil = sub.nextBillingDate.difference(now).inDays;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NeumorphicCard(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _getCategoryColor(
                          sub.category,
                        ).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.calendar_today_outlined,
                        color: _getCategoryColor(sub.category),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sub.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: daysUntil == 0
                                  ? AppColors.errorContainer
                                  : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              daysUntil == 0 ? '今日' : '$daysUntil日後',
                              style: TextStyle(
                                fontSize: 12,
                                color: daysUntil == 0
                                    ? AppColors.error
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '¥${_currencyFormat.format(sub.price.round())}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _getCategoryColor(sub.category),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  /// カテゴリ別セクション
  Widget _buildCategorySection(ExpenseProvider provider) {
    final categoryTotals = <ExpenseCategory, double>{};

    for (final expense in provider.monthlyExpenses) {
      categoryTotals[expense.category] =
          (categoryTotals[expense.category] ?? 0) + expense.amount;
    }

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'カテゴリ別',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        if (sortedCategories.isEmpty)
          NeumorphicContainer(
            padding: const EdgeInsets.all(32),
            borderRadius: 20,
            type: NeumorphicType.concave,
            child: Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.pie_chart_outline,
                      color: AppColors.textSecondary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '支出を記録してみましょう',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          NeumorphicCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: sortedCategories.take(4).map((entry) {
                final total = provider.monthlyTotal;
                final percentage = total > 0 ? (entry.value / total) * 100 : 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _getExpenseCategoryColor(
                                entry.key,
                              ).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _getExpenseCategoryIcon(entry.key),
                              color: _getExpenseCategoryColor(entry.key),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              entry.key.displayName,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${percentage.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _getExpenseCategoryColor(entry.key),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '¥${_currencyFormat.format(entry.value.round())}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      NeumorphicProgressBar(
                        progress: percentage / 100,
                        height: 8,
                        progressColor: _getExpenseCategoryColor(entry.key),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  /// 最近のアクティビティセクション
  Widget _buildRecentSection(ExpenseProvider provider) {
    final recentExpenses = provider.monthlyExpenses
        .where((expense) => !expense.isSubscription)
        .take(5)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '最近のアクティビティ',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        if (recentExpenses.isEmpty)
          NeumorphicContainer(
            padding: const EdgeInsets.all(32),
            borderRadius: 20,
            type: NeumorphicType.concave,
            child: Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_circle_outline,
                      color: AppColors.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '支出を記録してみましょう',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          NeumorphicCard(
            padding: EdgeInsets.zero,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentExpenses.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: AppColors.border.withValues(alpha: 0.5),
                indent: 72,
              ),
              itemBuilder: (context, index) {
                final expense = recentExpenses[index];
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _getExpenseCategoryColor(
                            expense.category,
                          ).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getExpenseCategoryIcon(expense.category),
                          color: _getExpenseCategoryColor(expense.category),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              expense.description,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormat('M/d (E)', 'ja').format(expense.date),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '¥${_currencyFormat.format(expense.amount.round())}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _getExpenseCategoryColor(expense.category),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  /// FAB
  Widget _buildFAB() {
    return NeumorphicButton(
      onPressed: _showQuickActionModal,
      isCircle: true,
      width: 64,
      height: 64,
      gradient: AppColors.primaryGradient,
      padding: EdgeInsets.zero,
      child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
    );
  }

  /// クイックアクションモーダル
  void _showQuickActionModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 320,
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 5,
                margin: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  color: AppColors.textTertiary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                '新規追加',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildModalAction(
                      icon: Icons.subscriptions_outlined,
                      label: 'サブスク',
                      color: AppColors.primary,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/subscription-form');
                      },
                    ),
                    const SizedBox(width: 24),
                    _buildModalAction(
                      icon: Icons.receipt_long_outlined,
                      label: '支出',
                      color: AppColors.accent,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/expense-form');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModalAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return NeumorphicButton(
      onPressed: onTap,
      width: 130,
      height: 130,
      borderRadius: 28,
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// ローディング状態
  Widget _buildLoadingState() {
    return Center(
      child: NeumorphicContainer(
        padding: const EdgeInsets.all(24),
        borderRadius: 20,
        child: const CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 3,
        ),
      ),
    );
  }

  /// グリーティングメッセージ
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 18) return 'Good Afternoon';
    return 'Good Evening';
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

  /// 支出カテゴリ色を取得
  Color _getExpenseCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return AppColors.categoryFood;
      case ExpenseCategory.transport:
        return AppColors.categoryTransport;
      case ExpenseCategory.entertainment:
        return AppColors.categoryEntertainment;
      case ExpenseCategory.shopping:
        return AppColors.categoryOther;
      case ExpenseCategory.utility:
        return AppColors.categoryHealth;
      case ExpenseCategory.medical:
        return AppColors.categoryHealth;
      case ExpenseCategory.education:
        return AppColors.categoryEducation;
      case ExpenseCategory.subscription:
        return AppColors.primary;
      case ExpenseCategory.other:
        return AppColors.categoryOther;
    }
  }

  /// 支出カテゴリアイコンを取得
  IconData _getExpenseCategoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return Icons.restaurant_outlined;
      case ExpenseCategory.transport:
        return Icons.directions_car_outlined;
      case ExpenseCategory.entertainment:
        return Icons.movie_outlined;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag_outlined;
      case ExpenseCategory.utility:
        return Icons.flash_on_outlined;
      case ExpenseCategory.medical:
        return Icons.local_hospital_outlined;
      case ExpenseCategory.education:
        return Icons.school_outlined;
      case ExpenseCategory.subscription:
        return Icons.subscriptions_outlined;
      case ExpenseCategory.other:
        return Icons.more_horiz_outlined;
    }
  }
}
