import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';

enum MainTab {
  home(Icons.home_outlined, Icons.home_rounded),
  subscription(Icons.autorenew_outlined, Icons.autorenew_rounded),
  calendar(Icons.calendar_month_outlined, Icons.calendar_month_rounded),
  expense(
    Icons.account_balance_wallet_outlined,
    Icons.account_balance_wallet_rounded,
  ),
  analytics(Icons.bar_chart_outlined, Icons.bar_chart_rounded);

  const MainTab(this.icon, this.selectedIcon);

  final IconData icon;
  final IconData selectedIcon;

  String label(AppLocalizations l10n) => switch (this) {
    MainTab.home => l10n.tabHome,
    MainTab.subscription => l10n.tabSubscription,
    MainTab.calendar => l10n.tabCalendar,
    MainTab.expense => l10n.tabExpense,
    MainTab.analytics => l10n.tabAnalytics,
  };
}

class MainNavigationBar extends StatelessWidget {
  const MainNavigationBar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final MainTab selected;
  final ValueChanged<MainTab> onSelected;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selected.index,
    onDestinationSelected: (index) => onSelected(MainTab.values[index]),
    destinations: [
      for (final tab in MainTab.values)
        NavigationDestination(
          icon: Icon(tab.icon),
          selectedIcon: Icon(tab.selectedIcon),
          label: tab.label(context.l10n),
        ),
    ],
  );
}
