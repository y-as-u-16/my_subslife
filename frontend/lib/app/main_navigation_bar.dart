import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';

enum MainTab {
  home('ホーム', Icons.home_outlined, Icons.home_rounded),
  subscription(
    'サブスク',
    Icons.subscriptions_outlined,
    Icons.subscriptions_rounded,
  ),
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
  analytics('分析', Icons.analytics_outlined, Icons.analytics_rounded);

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
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.background,
      boxShadow: [
        const BoxShadow(
          color: Colors.white,
          offset: Offset(0, -4),
          blurRadius: 8,
        ),
        BoxShadow(
          color: AppColors.shadowDark.withValues(alpha: 0.3),
          offset: const Offset(0, -2),
          blurRadius: 8,
        ),
      ],
    ),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final tab in MainTab.values)
              _TabItem(
                tab: tab,
                isSelected: tab == selected,
                onTap: () => onSelected(tab),
              ),
          ],
        ),
      ),
    ),
  );
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  static const _duration = Duration(milliseconds: 200);
  static const _selectedScale = 1.05;

  final MainTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1, end: isSelected ? _selectedScale : 1),
        duration: _duration,
        builder: (_, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSelected ? AppColors.neumorphicSoft : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: _duration,
                child: Icon(
                  isSelected ? tab.selectedIcon : tab.icon,
                  key: ValueKey(isSelected),
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tab.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
