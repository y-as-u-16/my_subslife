import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/empty_state.dart';
import 'package:subslife/core/widgets/error_card.dart';
import 'package:subslife/core/widgets/loading_card.dart';
import 'package:subslife/core/widgets/screen_entrance.dart';
import 'package:subslife/core/widgets/section_heading.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_screen.dart';
import 'package:subslife/features/subscription/presentation/subscription_list_view_model.dart';
import 'package:subslife/features/subscription/presentation/widgets/subscription_card.dart';
import 'package:subslife/features/subscription/presentation/widgets/subscription_list_header.dart';
import 'package:subslife/features/subscription/presentation/widgets/subscription_search_field.dart';
import 'package:subslife/features/subscription/presentation/widgets/subscription_stats.dart';
import 'package:subslife/features/subscription/presentation/widgets/subscription_status_filter.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => SubscriptionListViewModel(
      repository: context.read(),
      clock: context.read(),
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<SubscriptionListViewModel>().load());
    });
  }

  void _openForm([Subscription? subscription]) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SubscriptionFormScreen(subscription: subscription),
    ),
  );

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    final viewModel = context.watch<SubscriptionListViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenEntrance(
        fadeDuration: const Duration(milliseconds: 800),
        slideDuration: const Duration(milliseconds: 600),
        placeholder: _buildPlaceholder(viewModel),
        builder: (_) => _buildContent(viewModel),
      ),
    );
  }

  Widget? _buildPlaceholder(SubscriptionListViewModel viewModel) {
    if (viewModel.isLoading) return const LoadingCard();
    final errorMessage = viewModel.errorMessage;
    if (errorMessage == null) return null;
    return ErrorCard(message: errorMessage, onRetry: viewModel.retry);
  }

  Widget _buildContent(SubscriptionListViewModel viewModel) {
    final subscriptions = viewModel.visibleSubscriptions;
    return CustomScrollView(
      primary: false,
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: SubscriptionListHeader(
            monthlyTotal: viewModel.monthlyTotal,
            activeCount: viewModel.activeCount,
            onAdd: _openForm,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(child: _buildFilters(viewModel)),
        ),
        if (subscriptions.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: _buildEmptyState(viewModel),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.builder(
              itemCount: subscriptions.length,
              itemBuilder: (_, index) => SubscriptionCard(
                subscription: subscriptions[index],
                onTap: () => _openForm(subscriptions[index]),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildEmptyState(SubscriptionListViewModel viewModel) => EmptyState(
    icon: Icons.subscriptions_outlined,
    title: viewModel.isSearching ? '検索結果が見つかりません' : 'サブスクリプションがありません',
    description: viewModel.isSearching
        ? '別のキーワードで検索してみてください'
        : '右上のボタンから追加してください',
  );

  Widget _buildFilters(SubscriptionListViewModel viewModel) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SubscriptionSearchField(
        query: viewModel.searchQuery,
        onChanged: viewModel.search,
      ),
      const SizedBox(height: 16),
      Center(
        child: SubscriptionStatusFilter(
          selected: viewModel.selectedStatus,
          onSelected: viewModel.selectStatus,
        ),
      ),
      const SizedBox(height: 24),
      const SectionHeading('統計'),
      const SizedBox(height: 16),
      SubscriptionStats(
        yearlyTotal: viewModel.yearlyTotal,
        cancelledCount: viewModel.cancelledCount,
        upcomingCount: viewModel.upcomingCount,
      ),
      const SizedBox(height: 24),
      const SectionHeading('サブスクリプション'),
      const SizedBox(height: 16),
    ],
  );
}
