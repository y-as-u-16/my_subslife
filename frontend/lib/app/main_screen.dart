import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:subslife/features/home/presentation/home_screen.dart';
import 'package:subslife/features/subscription/presentation/subscription_screen.dart';
import 'package:subslife/features/calendar/presentation/calendar_screen.dart';
import 'package:subslife/features/expense/presentation/expense_screen.dart';
import 'package:subslife/features/analytics/presentation/analytics_screen.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_screen.dart';
import 'package:subslife/features/expense/presentation/expense_form_screen.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/ads/ad_service.dart';

/// ニューモーフィズムデザインのメインナビゲーション画面
/// 特徴：
/// - 柔らかな浮き出しナビゲーションバー
/// - スムーズなページ遷移
/// - パステルカラーのアクセント
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  late List<AnimationController> _tabAnimationControllers;

  final List<Widget> _screens = [
    const HomeScreen(),
    const SubscriptionScreen(),
    const CalendarScreen(),
    const ExpenseScreen(),
    const AnalyticsScreen(),
  ];

  final List<_NavItem> _navItems = [
    _NavItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'ホーム',
    ),
    _NavItem(
      icon: Icons.subscriptions_outlined,
      selectedIcon: Icons.subscriptions_rounded,
      label: 'サブスク',
    ),
    _NavItem(
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month_rounded,
      label: 'カレンダー',
    ),
    _NavItem(
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
      label: '家計簿',
    ),
    _NavItem(
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics_rounded,
      label: '分析',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    _tabAnimationControllers = List.generate(
      _navItems.length,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 200),
        vsync: this,
      ),
    );

    _tabAnimationControllers[0].forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final controller in _tabAnimationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onDestinationSelected(int index) {
    if (index == _currentIndex) return;

    HapticFeedback.lightImpact();

    _tabAnimationControllers[_currentIndex].reverse();
    _tabAnimationControllers[index].forward();

    setState(() {
      _currentIndex = index;
    });

    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: _screens,
            ),
          ),
          const AdBanner(),
        ],
      ),
      bottomNavigationBar: _buildNeumorphicNavBar(),
      floatingActionButton: _buildFloatingActionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  /// ニューモーフィズムスタイルのナビゲーションバー
  Widget _buildNeumorphicNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          const BoxShadow(
            color: Color(0xFFFFFFFF),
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
            children: List.generate(_navItems.length, (index) {
              return _buildNavItem(index);
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final item = _navItems[index];
    final isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () => _onDestinationSelected(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _tabAnimationControllers[index],
        builder: (context, child) {
          final animation = _tabAnimationControllers[index];
          final scale = 1.0 + (animation.value * 0.05);

          return Transform.scale(
            scale: scale,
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
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isSelected ? item.selectedIcon : item.icon,
                      key: ValueKey(isSelected),
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// FloatingActionButton
  /// 広告バナーの高さ分（50px + 余白）だけ上に配置
  Widget? _buildFloatingActionButton() {
    Widget? fab;

    switch (_currentIndex) {
      case 1: // サブスク画面
        fab = NeumorphicButton(
          onPressed: () => _navigateToSubscriptionForm(),
          isCircle: true,
          width: 56,
          height: 56,
          gradient: AppColors.primaryGradient,
          padding: EdgeInsets.zero,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        );
        break;
      case 3: // 家計簿画面
        fab = NeumorphicButton(
          onPressed: () => _navigateToExpenseForm(),
          isCircle: true,
          width: 56,
          height: 56,
          gradient: AppColors.primaryGradient,
          padding: EdgeInsets.zero,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        );
        break;
      default:
        return null;
    }

    // 広告バナーの高さ（50px）+ 余白（16px）分だけ上に移動
    return Padding(padding: const EdgeInsets.only(bottom: 66), child: fab);
  }

  void _navigateToSubscriptionForm() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const SubscriptionFormScreen()),
    );
  }

  void _navigateToExpenseForm() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const ExpenseFormScreen()));
  }
}

class _NavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// カスタムページ遷移
class CustomPageTransition extends PageRouteBuilder {
  final Widget child;
  final SlideDirection direction;

  CustomPageTransition({
    required this.child,
    this.direction = SlideDirection.right,
  }) : super(
         transitionDuration: const Duration(milliseconds: 300),
         reverseTransitionDuration: const Duration(milliseconds: 300),
         pageBuilder: (context, animation, secondaryAnimation) => child,
       );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    Offset begin;
    const end = Offset.zero;

    switch (direction) {
      case SlideDirection.right:
        begin = const Offset(1.0, 0.0);
        break;
      case SlideDirection.left:
        begin = const Offset(-1.0, 0.0);
        break;
      case SlideDirection.up:
        begin = const Offset(0.0, 1.0);
        break;
      case SlideDirection.down:
        begin = const Offset(0.0, -1.0);
        break;
    }

    final slideTween = Tween(begin: begin, end: end);
    final curveTween = CurveTween(curve: Curves.easeInOutCubic);
    final fadeTween = Tween<double>(begin: 0.0, end: 1.0);

    return SlideTransition(
      position: animation.drive(slideTween.chain(curveTween)),
      child: FadeTransition(opacity: animation.drive(fadeTween), child: child),
    );
  }
}

enum SlideDirection { left, right, up, down }
