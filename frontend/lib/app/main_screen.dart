import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:subslife/app/ads_preparer.dart';
import 'package:subslife/app/main_navigation_bar.dart';
import 'package:subslife/core/ads/ad_banner.dart';
import 'package:subslife/features/analytics/presentation/analytics_screen.dart';
import 'package:subslife/features/calendar/presentation/calendar_screen.dart';
import 'package:subslife/features/expense/presentation/expense_screen.dart';
import 'package:subslife/features/home/presentation/home_screen.dart';
import 'package:subslife/features/subscription/presentation/subscription_screen.dart';

/// 下のタブで 5 つの画面を切り替える、アプリの土台。
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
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
  Widget build(BuildContext context) => AdsPreparer(
    isAtHome: _selectedTab == MainTab.home,
    child: Scaffold(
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
          const AdBanner(),
        ],
      ),
      bottomNavigationBar: MainNavigationBar(
        selected: _selectedTab,
        onSelected: _selectTab,
      ),
    ),
  );
}
