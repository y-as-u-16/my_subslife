import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:subslife/features/subscription/presentation/subscription_provider.dart';
import 'package:subslife/features/expense/presentation/expense_provider.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';

/// ニューモーフィズムデザインの分析画面
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final NumberFormat _currencyFormat = NumberFormat('#,###');
  int _touchedIndex = -1;
  bool _showSubscriptionAnalysis = true;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fadeController.forward();
    });
  }

  @override
  void dispose() {
    _fadeController.stop();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer2<SubscriptionProvider, ExpenseProvider>(
        builder: (context, subscriptionProvider, expenseProvider, child) {
          if (subscriptionProvider.isLoading || expenseProvider.isLoading) {
            return _buildLoadingState();
          }

          return FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ヘッダー
                SliverToBoxAdapter(child: _buildHeader()),

                // 月間サマリー
                SliverToBoxAdapter(
                  child: _buildMonthlySummary(
                    subscriptionProvider,
                    expenseProvider,
                  ),
                ),

                // 分析切り替えタブ
                SliverToBoxAdapter(child: _buildAnalysisTabs()),

                // カテゴリ別円グラフ
                SliverToBoxAdapter(
                  child: _showSubscriptionAnalysis
                      ? _buildCategoryChart(subscriptionProvider)
                      : _buildExpenseCategoryChart(expenseProvider),
                ),

                // カテゴリ別支出リスト
                SliverToBoxAdapter(
                  child: _showSubscriptionAnalysis
                      ? _buildCategoryList(subscriptionProvider)
                      : _buildExpenseCategoryList(expenseProvider),
                ),

                // 月間推移グラフ
                SliverToBoxAdapter(
                  child: _buildMonthlyTrendChart(expenseProvider),
                ),

                // 下部余白
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          );
        },
      ),
    );
  }

  /// ヘッダー
  Widget _buildHeader() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '分析',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 4),
            Text(
              '支出パターンを可視化',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 月間サマリー
  Widget _buildMonthlySummary(
    SubscriptionProvider subscriptionProvider,
    ExpenseProvider expenseProvider,
  ) {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final monthlyExpenses = expenseProvider.getExpensesForMonth(thisMonth);
    final totalExpenses = monthlyExpenses.fold(
      0.0,
      (sum, expense) => sum + expense.amount,
    );
    final totalSubscriptions = subscriptionProvider.totalMonthlyAmount;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: NeumorphicContainer(
        padding: const EdgeInsets.all(24),
        borderRadius: 24,
        child: Column(
          children: [
            const Text(
              '今月の総支出',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  '¥',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  _currencyFormat.format(
                    (totalExpenses + totalSubscriptions).round(),
                  ),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -2,
                    height: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSummaryItem(
                  'サブスク',
                  '¥${_currencyFormat.format(totalSubscriptions.round())}',
                  AppColors.primary,
                  Icons.subscriptions_outlined,
                ),
                Container(width: 1, height: 40, color: AppColors.border),
                _buildSummaryItem(
                  'その他支出',
                  '¥${_currencyFormat.format(totalExpenses.round())}',
                  AppColors.accent,
                  Icons.account_balance_wallet_outlined,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Row(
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
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 分析切り替えタブ
  Widget _buildAnalysisTabs() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: NeumorphicContainer(
        padding: const EdgeInsets.all(6),
        borderRadius: 20,
        type: NeumorphicType.concave,
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _showSubscriptionAnalysis = true),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: _showSubscriptionAnalysis
                        ? AppColors.primaryGradient
                        : null,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: _showSubscriptionAnalysis
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      'サブスク分析',
                      style: TextStyle(
                        color: _showSubscriptionAnalysis
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _showSubscriptionAnalysis = false),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: !_showSubscriptionAnalysis
                        ? AppColors.primaryGradient
                        : null,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: !_showSubscriptionAnalysis
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      '支出分析',
                      style: TextStyle(
                        color: !_showSubscriptionAnalysis
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// カテゴリ別円グラフ（サブスクリプション）
  Widget _buildCategoryChart(SubscriptionProvider provider) {
    final categoryData = _getCategoryData(provider);

    if (categoryData.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: NeumorphicContainer(
          padding: const EdgeInsets.all(32),
          borderRadius: 24,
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
                    Icons.pie_chart_outline,
                    size: 32,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'サブスクリプションがありません',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'カテゴリ別支出',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          NeumorphicContainer(
            padding: const EdgeInsets.all(24),
            borderRadius: 24,
            child: SizedBox(
              height: 240,
              child: PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          _touchedIndex = -1;
                          return;
                        }
                        _touchedIndex = pieTouchResponse
                            .touchedSection!
                            .touchedSectionIndex;
                      });
                    },
                  ),
                  sectionsSpace: 3,
                  centerSpaceRadius: 60,
                  sections: _buildPieSections(categoryData),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 支出カテゴリ別円グラフ
  Widget _buildExpenseCategoryChart(ExpenseProvider provider) {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final monthlyExpenses = provider.getExpensesForMonth(thisMonth);
    final categoryData = <ExpenseCategory, double>{};

    for (final expense in monthlyExpenses) {
      categoryData[expense.category] =
          (categoryData[expense.category] ?? 0) + expense.amount;
    }

    if (categoryData.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: NeumorphicContainer(
          padding: const EdgeInsets.all(32),
          borderRadius: 24,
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
                    Icons.pie_chart_outline,
                    size: 32,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '今月の支出データがありません',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'カテゴリ別支出',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          NeumorphicContainer(
            padding: const EdgeInsets.all(24),
            borderRadius: 24,
            child: SizedBox(
              height: 240,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 60,
                  sections: _buildExpensePieSections(categoryData),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections(
    Map<SubscriptionCategory, double> categoryData,
  ) {
    final totalAmount = categoryData.values.fold(0.0, (a, b) => a + b);
    int index = 0;

    return categoryData.entries.map((entry) {
      final isTouched = index == _touchedIndex;
      final percentage = (entry.value / totalAmount * 100);
      final radius = isTouched ? 55.0 : 45.0;
      final color = _getCategoryColor(entry.key);

      index++;

      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: isTouched ? '${percentage.toStringAsFixed(0)}%' : '',
        radius: radius,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        badgeWidget: isTouched
            ? null
            : Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  boxShadow: AppColors.neumorphicSoft,
                ),
                child: Icon(
                  _getCategoryIcon(entry.key),
                  size: 16,
                  color: color,
                ),
              ),
        badgePositionPercentageOffset: 1.3,
      );
    }).toList();
  }

  List<PieChartSectionData> _buildExpensePieSections(
    Map<ExpenseCategory, double> categoryData,
  ) {
    final totalAmount = categoryData.values.fold(0.0, (a, b) => a + b);

    return categoryData.entries.map((entry) {
      final percentage = (entry.value / totalAmount * 100);
      final color = _getExpenseCategoryColor(entry.key);

      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 45,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  /// カテゴリ別支出リスト（サブスクリプション）
  Widget _buildCategoryList(SubscriptionProvider provider) {
    final categoryData = _getCategoryData(provider);

    if (categoryData.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedCategories = categoryData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'カテゴリ詳細',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...sortedCategories.map((entry) {
            final totalAmount = categoryData.values.fold(0.0, (a, b) => a + b);
            final percentage = entry.value / totalAmount;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NeumorphicCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _getCategoryColor(
                          entry.key,
                        ).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getCategoryIcon(entry.key),
                        color: _getCategoryColor(entry.key),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.key.displayName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '¥${_currencyFormat.format(entry.value.round())}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: _getCategoryColor(entry.key),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Stack(
                            children: [
                              Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              FractionallySizedBox(
                                widthFactor: percentage,
                                child: Container(
                                  height: 6,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        _getCategoryColor(entry.key),
                                        _getCategoryColor(
                                          entry.key,
                                        ).withValues(alpha: 0.7),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${(percentage * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// 支出カテゴリ別リスト
  Widget _buildExpenseCategoryList(ExpenseProvider provider) {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final monthlyExpenses = provider.getExpensesForMonth(thisMonth);
    final categoryData = <ExpenseCategory, double>{};

    for (final expense in monthlyExpenses) {
      categoryData[expense.category] =
          (categoryData[expense.category] ?? 0) + expense.amount;
    }

    if (categoryData.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedCategories = categoryData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'カテゴリ詳細',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...sortedCategories.map((entry) {
            final totalAmount = categoryData.values.fold(0.0, (a, b) => a + b);
            final percentage = entry.value / totalAmount;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NeumorphicCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _getExpenseCategoryColor(
                          entry.key,
                        ).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getExpenseCategoryIcon(entry.key),
                        color: _getExpenseCategoryColor(entry.key),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.key.displayName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '¥${_currencyFormat.format(entry.value.round())}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: _getExpenseCategoryColor(entry.key),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Stack(
                            children: [
                              Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              FractionallySizedBox(
                                widthFactor: percentage,
                                child: Container(
                                  height: 6,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        _getExpenseCategoryColor(entry.key),
                                        _getExpenseCategoryColor(
                                          entry.key,
                                        ).withValues(alpha: 0.7),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${(percentage * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// 月間推移グラフ
  Widget _buildMonthlyTrendChart(ExpenseProvider provider) {
    final monthlyData = _getMonthlyTrendData(provider);

    if (monthlyData.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '月間推移',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          NeumorphicContainer(
            padding: const EdgeInsets.all(24),
            borderRadius: 24,
            child: SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: monthlyData.values.isEmpty
                      ? 100000
                      : monthlyData.values.reduce((a, b) => a > b ? a : b) *
                            1.2,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (group) => AppColors.surface,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final month = monthlyData.keys.elementAt(
                          group.x.toInt(),
                        );
                        return BarTooltipItem(
                          '${DateFormat('M月').format(month)}\n¥${_currencyFormat.format(rod.toY.round())}',
                          const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < monthlyData.length) {
                            final month = monthlyData.keys.elementAt(index);
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                DateFormat('M月').format(month),
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '¥${(value / 1000).toStringAsFixed(0)}K',
                            style: const TextStyle(
                              color: AppColors.textTertiary,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: monthlyData.values.isEmpty
                        ? 25000
                        : monthlyData.values.reduce((a, b) => a > b ? a : b) /
                              4,
                    getDrawingHorizontalLine: (value) =>
                        FlLine(color: AppColors.border, strokeWidth: 1),
                  ),
                  barGroups: _buildBarGroups(monthlyData),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<BarChartGroupData> _buildBarGroups(Map<DateTime, double> monthlyData) {
    int index = 0;
    return monthlyData.entries.map((entry) {
      final currentIndex = index++;
      return BarChartGroupData(
        x: currentIndex,
        barRods: [
          BarChartRodData(
            toY: entry.value,
            gradient: AppColors.primaryGradient,
            width: 20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ],
      );
    }).toList();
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

  /// カテゴリ別データを取得
  Map<SubscriptionCategory, double> _getCategoryData(
    SubscriptionProvider provider,
  ) {
    final Map<SubscriptionCategory, double> data = {};

    for (final subscription in provider.activeSubscriptions) {
      data[subscription.category] =
          (data[subscription.category] ?? 0) + subscription.price;
    }

    return data;
  }

  /// 月間推移データを取得
  Map<DateTime, double> _getMonthlyTrendData(ExpenseProvider provider) {
    final Map<DateTime, double> data = {};
    final now = DateTime.now();

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i);
      final expenses = provider.getExpensesForMonth(month);
      final total = expenses.fold(0.0, (sum, expense) => sum + expense.amount);
      if (total > 0) {
        data[month] = total;
      }
    }

    return data;
  }

  /// サブスクリプションカテゴリ色を取得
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

  /// サブスクリプションカテゴリアイコンを取得
  IconData _getCategoryIcon(SubscriptionCategory category) {
    switch (category) {
      case SubscriptionCategory.entertainment:
        return Icons.play_circle_outline;
      case SubscriptionCategory.work:
        return Icons.work_outline;
      case SubscriptionCategory.lifestyle:
        return Icons.home_outlined;
      case SubscriptionCategory.education:
        return Icons.school_outlined;
      case SubscriptionCategory.health:
        return Icons.favorite_outline;
      case SubscriptionCategory.other:
        return Icons.more_horiz_outlined;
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
      case ExpenseCategory.utility:
        return AppColors.categoryHealth;
      case ExpenseCategory.medical:
        return AppColors.categoryHealth;
      case ExpenseCategory.shopping:
        return AppColors.categoryOther;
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
      case ExpenseCategory.utility:
        return Icons.flash_on_outlined;
      case ExpenseCategory.medical:
        return Icons.local_hospital_outlined;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag_outlined;
      case ExpenseCategory.education:
        return Icons.school_outlined;
      case ExpenseCategory.subscription:
        return Icons.subscriptions_outlined;
      case ExpenseCategory.other:
        return Icons.more_horiz_outlined;
    }
  }
}
