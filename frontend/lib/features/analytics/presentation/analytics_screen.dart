import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/widgets/choice_pills.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/hero_tiles.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/share_row.dart';
import 'package:subslife/core/widgets/yen_text.dart';
import 'package:subslife/features/analytics/presentation/analytics_view_model.dart';
import 'package:subslife/features/analytics/presentation/category_amount.dart';
import 'package:subslife/features/analytics/presentation/widgets/monthly_trend_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => AnalyticsViewModel(
      subscriptions: context.read(),
      expenses: context.read(),
      clock: context.read(),
      dayChanges: context.read(),
    ),
    child: const _AnalyticsView(),
  );
}

class _AnalyticsView extends StatelessWidget {
  const _AnalyticsView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AnalyticsViewModel>();
    final trend = viewModel.monthlyTrend;
    return HeroScaffold(
      title: '分析',
      isLoading: viewModel.isLoading,
      errorMessage: viewModel.isLoadFailed ? '記録を読み込めませんでした' : null,
      onRetry: viewModel.retry,
      hero: _buildHero(context, viewModel),
      slivers: [
        SliverList.list(
          children: [
            const SectionTitle('カテゴリ別'),
            ChoicePills(
              values: AnalyticsTab.values,
              selected: viewModel.selectedTab,
              labelOf: (tab) => switch (tab) {
                AnalyticsTab.subscription => 'サブスク',
                AnalyticsTab.expense => '今月の支出',
              },
              onSelected: viewModel.selectTab,
            ),
            const SizedBox(height: 14),
            _buildShares(viewModel),
            if (trend.isNotEmpty) ...[
              const SectionTitle('支出の推移'),
              MonthlyTrendChart(trend: trend),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildHero(BuildContext context, AnalyticsViewModel viewModel) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroFigure(
            label: '今月の合計',
            value: YenText(viewModel.total, style: context.heroValueStyle),
          ),
          const SizedBox(height: 14),
          HeroTiles([
            (label: 'サブスク', amount: viewModel.subscriptionTotal),
            (label: '支出', amount: viewModel.expenseTotal),
          ]),
        ],
      );

  Widget _buildShares(AnalyticsViewModel viewModel) {
    final amounts = _categoryAmounts(viewModel);
    if (amounts.isEmpty) {
      return EmptyState(
        icon: Icons.bar_chart_rounded,
        title: switch (viewModel.selectedTab) {
          AnalyticsTab.subscription => 'サブスクリプションがありません',
          AnalyticsTab.expense => '今月の支出データがありません',
        },
      );
    }
    final total = amounts.total;
    final sorted = [...amounts]..sort((a, b) => b.amount.compareTo(a.amount));
    return SectionCard(
      children: [
        for (final CategoryAmount(:icon, :label, :amount) in sorted)
          ShareRow(
            icon: icon,
            label: label,
            amount: amount,
            ratio: total > 0 ? amount / total : 0,
          ),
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
}
