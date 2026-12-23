import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/widgets/choice_pills.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/list_row.dart';
import 'package:subslife/core/widgets/round_icon_button.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/yen_text.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_screen.dart';
import 'package:subslife/features/subscription/presentation/subscription_list_view_model.dart';
import 'package:subslife/features/subscription/presentation/subscription_style.dart';
import 'package:subslife/features/subscription/presentation/widgets/subscription_search_field.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => SubscriptionListViewModel(
      repository: context.read(),
      clock: context.read(),
      dayChanges: context.read(),
    ),
    child: const _SubscriptionView(),
  );
}

class _SubscriptionView extends StatefulWidget {
  const _SubscriptionView();

  @override
  State<_SubscriptionView> createState() => _SubscriptionViewState();
}

class _SubscriptionViewState extends State<_SubscriptionView> {
  bool _isSearchOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<SubscriptionListViewModel>().load());
    });
  }

  void _openForm([Subscription? subscription]) => unawaited(
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SubscriptionFormScreen(subscription: subscription),
      ),
    ),
  );

  void _toggleSearch(SubscriptionListViewModel viewModel) {
    // 欄を閉じたあとも絞り込みが残ると、件数が減った理由が分からなくなる。
    if (_isSearchOpen) viewModel.search('');
    setState(() => _isSearchOpen = !_isSearchOpen);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SubscriptionListViewModel>();
    final subscriptions = viewModel.visibleSubscriptions;
    return HeroScaffold(
      title: 'サブスク',
      actions: [
        RoundIconButton(
          icon: _isSearchOpen ? Icons.search_off_rounded : Icons.search_rounded,
          label: _isSearchOpen ? '検索をやめる' : '検索',
          onPressed: () => _toggleSearch(viewModel),
        ),
        RoundIconButton(
          icon: Icons.add_rounded,
          label: 'サブスクを追加',
          onPressed: _openForm,
          isPrimary: true,
        ),
      ],
      isLoading: viewModel.isLoading,
      errorMessage: viewModel.isLoadFailed ? '記録を読み込めませんでした' : null,
      onRetry: viewModel.load,
      hero: _buildHero(viewModel),
      slivers: [
        SliverToBoxAdapter(child: _buildFilters(viewModel)),
        if (subscriptions.isEmpty)
          SliverToBoxAdapter(child: _buildEmptyState(viewModel))
        else
          SliverSectionCard(
            itemCount: subscriptions.length,
            itemBuilder: (_, index) =>
                _buildRow(viewModel, subscriptions[index]),
          ),
      ],
    );
  }

  Widget _buildHero(SubscriptionListViewModel viewModel) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HeroFigure(
        label: '毎月',
        value: YenText(viewModel.monthlyTotal, style: context.heroValueStyle),
      ),
      Text(
        '1年で ${formatYen(viewModel.yearlyTotal)}',
        style: context.heroLabelStyle,
      ),
    ],
  );

  Widget _buildFilters(SubscriptionListViewModel viewModel) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isSearchOpen) ...[
          SubscriptionSearchField(
            query: viewModel.searchQuery,
            onChanged: viewModel.search,
          ),
          const SizedBox(height: 14),
        ],
        ChoicePills(
          values: SubscriptionStatus.values,
          selected: viewModel.selectedStatus,
          labelOf: (status) {
            final label = switch (status) {
              SubscriptionStatus.trial => 'トライアル',
              _ => status.displayName,
            };
            return '$label ${viewModel.countOf(status)}';
          },
          onSelected: viewModel.selectStatus,
        ),
      ],
    ),
  );

  Widget _buildRow(
    SubscriptionListViewModel viewModel,
    Subscription subscription,
  ) {
    final date = DateFormat(
      'M月d日',
    ).format(viewModel.nextBillingDateOf(subscription));
    return ListRow(
      leading: RowCircle.icon(subscription.category.icon),
      title: subscription.name,
      subtitle: '次は $date',
      trailing: YenText(
        subscription.price,
        unit: '/ ${subscription.billingCycle.shortName}',
      ),
      onTap: () => _openForm(subscription),
    );
  }

  Widget _buildEmptyState(SubscriptionListViewModel viewModel) {
    if (viewModel.isSearching) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: '検索結果が見つかりません',
        description: '別のキーワードで検索してみてください',
      );
    }
    return EmptyState(
      icon: Icons.autorenew_rounded,
      title: 'サブスクリプションがありません',
      description: viewModel.selectedStatus == SubscriptionStatus.active
          ? '右上の＋から追加できます'
          : null,
    );
  }
}
