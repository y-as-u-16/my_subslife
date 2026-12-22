import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:subslife/app/main_navigation_bar.dart';
import 'package:subslife/core/ads/ad_banner.dart';
import 'package:subslife/core/ads/ad_service.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/features/analytics/presentation/analytics_screen.dart';
import 'package:subslife/features/calendar/presentation/calendar_screen.dart';
import 'package:subslife/features/expense/presentation/expense_form_screen.dart';
import 'package:subslife/features/expense/presentation/expense_screen.dart';
import 'package:subslife/features/home/presentation/home_screen.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_screen.dart';
import 'package:subslife/features/subscription/presentation/subscription_screen.dart';

/// 下のタブで 5 つの画面を切り替える、アプリの土台。
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // 広告バナーの高さ 50 と余白 16 の分だけ、追加ボタンを上へずらす。
  static const _addButtonBottomPadding = 66.0;

  final _pageController = PageController();
  MainTab _selectedTab = MainTab.home;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(MainTab tab) {
    if (tab == _selectedTab) return;
    unawaited(HapticFeedback.lightImpact());
    setState(() => _selectedTab = tab);
    _pageController.jumpToPage(tab.index);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: Column(
      children: [
        Expanded(
          child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final tab in MainTab.values)
                switch (tab) {
                  MainTab.home => const HomeScreen(),
                  MainTab.subscription => const SubscriptionScreen(),
                  MainTab.calendar => const CalendarScreen(),
                  MainTab.expense => const ExpenseScreen(),
                  MainTab.analytics => const AnalyticsScreen(),
                },
            ],
          ),
        ),
        AdBanner(adUnitId: context.read<AdService>().bannerAdUnitId),
      ],
    ),
    bottomNavigationBar: MainNavigationBar(
      selected: _selectedTab,
      onSelected: _selectTab,
    ),
    floatingActionButton: _buildAddButton(),
  );

  Widget? _buildAddButton() => switch (_selectedTab) {
    MainTab.subscription => _addButton(const SubscriptionFormScreen()),
    MainTab.expense => _addButton(const ExpenseFormScreen()),
    MainTab.home || MainTab.calendar || MainTab.analytics => null,
  };

  Widget _addButton(Widget form) => Padding(
    padding: const EdgeInsets.only(bottom: _addButtonBottomPadding),
    child: NeumorphicButton(
      onPressed: () => unawaited(
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => form)),
      ),
      isCircle: true,
      width: 56,
      height: 56,
      gradient: AppColors.primaryGradient,
      padding: EdgeInsets.zero,
      child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
    ),
  );
}
