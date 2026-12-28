import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/widgets/choice_pills.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/hero_tiles.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/share_row.dart';
import 'package:subslife/core/widgets/money_text.dart';
import 'package:subslife/features/analytics/presentation/analytics_view_model.dart';
import 'package:subslife/features/analytics/presentation/category_amount.dart';
import 'package:subslife/features/analytics/presentation/widgets/monthly_trend_chart.dart';
import 'package:subslife/features/currency/presentation/widgets/rate_note.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => AnalyticsViewModel(
      subscriptions: context.read(),
      expenses: context.read(),
      currency: context.read(),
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
    final l10n = context.l10n;
    return HeroScaffold(
      title: l10n.analyticsTitle,
      isLoading: viewModel.isLoading,
      errorMessage: viewModel.isLoadFailed ? l10n.commonLoadFailed : null,
      onRetry: viewModel.retry,
      hero: _buildHero(context, viewModel),
      slivers: [
        SliverList.list(
          children: [
            SectionTitle(l10n.analyticsCategoriesTitle),
            ChoicePills(
              values: AnalyticsTab.values,
              selected: viewModel.selectedTab,
              labelOf: (tab) => switch (tab) {
                AnalyticsTab.subscription => l10n.analyticsSubscription,
                AnalyticsTab.expense => l10n.analyticsTabExpense,
              },
              onSelected: viewModel.selectTab,
            ),
            const SizedBox(height: 14),
            _buildShares(l10n, viewModel),
            if (trend.isNotEmpty) ...[
              SectionTitle(l10n.analyticsTrendTitle),
              MonthlyTrendChart(trend: trend, currency: viewModel.currency),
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
            label: context.l10n.analyticsTotal,
            value: MoneyText(viewModel.total, style: context.heroValueStyle),
          ),
          const SizedBox(height: 14),
          HeroTiles([
            (
              label: context.l10n.analyticsSubscription,
              amount: viewModel.subscriptionTotal.money,
            ),
            (
              label: context.l10n.analyticsExpense,
              amount: viewModel.expenseTotal,
            ),
          ]),
          RateNote(viewModel.subscriptionTotal),
        ],
      );

  Widget _buildShares(AppLocalizations l10n, AnalyticsViewModel viewModel) {
    final amounts = _categoryAmounts(l10n, viewModel);
    if (amounts.isEmpty) {
      return EmptyState(
        icon: Icons.bar_chart_rounded,
        title: switch (viewModel.selectedTab) {
          AnalyticsTab.subscription =>
            switch (viewModel.subscriptionTotal.missingCount) {
              0 => l10n.analyticsSubscriptionEmpty,
              final count => l10n.currencyMissing(count),
            },
          AnalyticsTab.expense => l10n.analyticsExpenseEmpty,
        },
      );
    }
    final total = amounts.total;
    final sorted = [...amounts]
      ..sort((a, b) => b.amount.amount.compareTo(a.amount.amount));
    return SectionCard(
      children: [
        for (final CategoryAmount(:icon, :label, :amount) in sorted)
          ShareRow(
            icon: icon,
            label: label,
            amount: amount,
            ratio: total > 0 ? amount.amount / total : 0,
          ),
      ],
    );
  }

  List<CategoryAmount> _categoryAmounts(
    AppLocalizations l10n,
    AnalyticsViewModel viewModel,
  ) => switch (viewModel.selectedTab) {
    AnalyticsTab.subscription => [
      for (final MapEntry(:key, :value)
          in viewModel.subscriptionAmounts.entries)
        CategoryAmount.ofSubscription(l10n, key, value),
    ],
    AnalyticsTab.expense => [
      for (final MapEntry(:key, :value) in viewModel.expenseAmounts.entries)
        CategoryAmount.ofExpense(l10n, key, value),
    ],
  };
}
