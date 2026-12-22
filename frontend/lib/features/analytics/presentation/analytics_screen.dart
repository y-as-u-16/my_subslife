import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/empty_card.dart';
import 'package:subslife/core/widgets/loading_card.dart';
import 'package:subslife/core/widgets/screen_entrance.dart';
import 'package:subslife/core/widgets/screen_title.dart';
import 'package:subslife/core/widgets/section_heading.dart';
import 'package:subslife/features/analytics/presentation/analytics_view_model.dart';
import 'package:subslife/features/analytics/presentation/category_amount.dart';
import 'package:subslife/features/analytics/presentation/widgets/analysis_tabs.dart';
import 'package:subslife/features/analytics/presentation/widgets/category_detail_card.dart';
import 'package:subslife/features/analytics/presentation/widgets/category_pie_chart.dart';
import 'package:subslife/features/analytics/presentation/widgets/monthly_trend_chart.dart';
import 'package:subslife/features/analytics/presentation/widgets/total_summary_card.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => AnalyticsViewModel(
      subscriptions: context.read(),
      expenses: context.read(),
      clock: context.read(),
    ),
    child: const _AnalyticsView(),
  );
}

class _AnalyticsView extends StatelessWidget {
  const _AnalyticsView();

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    final viewModel = context.watch<AnalyticsViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenEntrance(
        fadeDuration: const Duration(milliseconds: 600),
        placeholder: viewModel.isLoading ? const LoadingCard() : null,
        builder: (_) => _buildContent(viewModel),
      ),
    );
  }

  Widget _buildContent(AnalyticsViewModel viewModel) {
    final amounts = _categoryAmounts(viewModel);
    final trend = viewModel.monthlyTrend;
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverToBoxAdapter(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: ScreenTitle(title: '分析', subtitle: '支出パターンを可視化'),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: TotalSummaryCard(
              total: viewModel.total,
              subscriptionTotal: viewModel.subscriptionTotal,
              expenseTotal: viewModel.expenseTotal,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverToBoxAdapter(
            child: AnalysisTabs(
              selected: viewModel.selectedTab,
              onSelected: viewModel.selectTab,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: _buildChart(amounts, viewModel.selectedTab),
          ),
        ),
        if (amounts.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(child: _buildDetails(amounts)),
          ),
        if (trend.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(
              child: _Section(
                title: '月間推移',
                children: [MonthlyTrendChart(trend: trend)],
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  List<CategoryAmount> _categoryAmounts(AnalyticsViewModel viewModel) =>
      switch (viewModel.selectedTab) {
        AnalyticsTab.subscription => [
          for (final MapEntry(:key, :value)
              in viewModel.subscriptionAmounts.entries)
            CategoryAmount.ofSubscription(key, value),
        ],
        AnalyticsTab.expense => [
          for (final MapEntry(:key, :value) in viewModel.expenseAmounts.entries)
            CategoryAmount.ofExpense(key, value),
        ],
      };

  Widget _buildChart(List<CategoryAmount> amounts, AnalyticsTab tab) {
    final isSubscription = tab == AnalyticsTab.subscription;
    if (amounts.isEmpty) {
      return EmptyCard(
        icon: Icons.pie_chart_outline,
        message: isSubscription ? 'サブスクリプションがありません' : '今月の支出データがありません',
        borderRadius: 24,
      );
    }
    return _Section(
      title: 'カテゴリ別支出',
      children: [
        CategoryPieChart(amounts: amounts, showsIcons: isSubscription),
      ],
    );
  }

  Widget _buildDetails(List<CategoryAmount> amounts) {
    final total = amounts.total;
    final sorted = [...amounts]..sort((a, b) => b.amount.compareTo(a.amount));
    return _Section(
      title: 'カテゴリ詳細',
      children: [
        for (final item in sorted)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CategoryDetailCard(item: item, ratio: item.amount / total),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [SectionHeading(title), const SizedBox(height: 16), ...children],
  );
}
