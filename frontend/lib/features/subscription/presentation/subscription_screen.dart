import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/widgets/choice_pills.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/list_row.dart';
import 'package:subslife/core/widgets/round_icon_button.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/money_text.dart';
import 'package:subslife/features/currency/presentation/widgets/rate_note.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_screen.dart';
import 'package:subslife/features/subscription/presentation/subscription_labels.dart';
import 'package:subslife/features/subscription/presentation/subscription_list_view_model.dart';
import 'package:subslife/features/subscription/presentation/subscription_style.dart';
import 'package:subslife/features/subscription/presentation/widgets/subscription_search_field.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => SubscriptionListViewModel(
      repository: context.read(),
      currency: context.read(),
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
    final l10n = context.l10n;
    final subscriptions = viewModel.visibleSubscriptions(
      categoryNameOf: (category) => category.label(l10n),
    );
    return HeroScaffold(
      title: l10n.subscriptionTitle,
      actions: [
        RoundIconButton(
          icon: _isSearchOpen ? Icons.search_off_rounded : Icons.search_rounded,
          label: _isSearchOpen
              ? l10n.subscriptionSearchClose
              : l10n.subscriptionSearch,
          onPressed: () => _toggleSearch(viewModel),
        ),
        RoundIconButton(
          icon: Icons.add_rounded,
          label: l10n.subscriptionAddButton,
          onPressed: _openForm,
          isPrimary: true,
        ),
      ],
      isLoading: viewModel.isLoading,
      errorMessage: viewModel.isLoadFailed ? l10n.commonLoadFailed : null,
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
        label: context.l10n.subscriptionPerMonth,
        value: MoneyText(
          viewModel.monthlyTotal.money,
          style: context.heroValueStyle,
        ),
      ),
      Text(
        context.l10n.subscriptionPerYear(
          context.l10n.moneyLabel(viewModel.yearlyTotal),
        ),
        style: context.heroLabelStyle,
      ),
      RateNote(viewModel.monthlyTotal),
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
              SubscriptionStatus.trial =>
                context.l10n.subscriptionStatusTrialShort,
              _ => status.label(context.l10n),
            };
            return context.l10n.subscriptionStatusCount(
              label,
              viewModel.countOf(status),
            );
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
    return ListRow(
      leading: RowCircle.icon(subscription.category.icon),
      title: subscription.name,
      subtitle: subscription.status == SubscriptionStatus.cancelled
          ? subscription.category.label(context.l10n)
          : context.l10n.subscriptionNextDate(
              viewModel.nextBillingDateOf(subscription),
            ),
      trailing: RowMoney(
        subscription.charge,
        converted: viewModel.convertedChargeOf(subscription),
        unit: subscription.billingCycle.priceUnit(context.l10n),
      ),
      onTap: () => _openForm(subscription),
    );
  }

  Widget _buildEmptyState(SubscriptionListViewModel viewModel) {
    if (viewModel.isSearching) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: context.l10n.subscriptionSearchEmpty,
        description: context.l10n.subscriptionSearchEmptyHint,
      );
    }
    return EmptyState(
      icon: Icons.autorenew_rounded,
      title: context.l10n.subscriptionEmpty,
      description: viewModel.selectedStatus == SubscriptionStatus.active
          ? context.l10n.subscriptionEmptyHint
          : null,
    );
  }
}
