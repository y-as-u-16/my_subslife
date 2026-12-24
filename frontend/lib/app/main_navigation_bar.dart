import 'package:flutter/material.dart';

enum MainTab {
  home('ホーム', Icons.home_outlined, Icons.home_rounded),
  subscription('サブスク', Icons.autorenew_outlined, Icons.autorenew_rounded),
  calendar(
    'カレンダー',
    Icons.calendar_month_outlined,
    Icons.calendar_month_rounded,
  ),
  expense(
    '家計簿',
    Icons.account_balance_wallet_outlined,
    Icons.account_balance_wallet_rounded,
  ),
  analytics('分析', Icons.bar_chart_outlined, Icons.bar_chart_rounded);

  const MainTab(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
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
          label: tab.label,
        ),
    ],
  );
}
