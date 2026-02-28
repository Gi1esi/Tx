import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../budgets/presentation/budgets_screen.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../insights/presentation/insights_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../transactions/presentation/transactions_screen.dart';

part 'shell_screen.g.dart';

// ── Tab index provider ────────────────────────────────────────────────────────

@riverpod
class ShellTab extends _$ShellTab {
  @override
  int build() => 0;

  void setTab(int index) => state = index;
}

// ── Shell ─────────────────────────────────────────────────────────────────────

class ShellScreen extends ConsumerWidget {
  const ShellScreen({super.key});

  static const _screens = [
    DashboardScreen(),
    InsightsScreen(),
    BudgetsScreen(),
    TransactionsScreen(),
    SettingsScreen(),
  ];

  static const _tabs = [
    _TabItem(
      label: 'Home',
      icon: HugeIcons.strokeRoundedHome01,
      activeIcon: HugeIcons.strokeRoundedHome03,
    ),
    _TabItem(
      label: 'Insights',
      icon: HugeIcons.strokeRoundedChartHistogram,
      activeIcon: HugeIcons.strokeRoundedChartHistogram,
    ),
    _TabItem(
      label: 'Budgets',
      icon: HugeIcons.strokeRoundedTarget01,
      activeIcon: HugeIcons.strokeRoundedTarget01,
    ),
    _TabItem(
      label: 'Transactions',
      icon: HugeIcons.strokeRoundedExchange01,
      activeIcon: HugeIcons.strokeRoundedExchange01,
    ),
    _TabItem(
      label: 'Settings',
      icon: HugeIcons.strokeRoundedSettings01,
      activeIcon: HugeIcons.strokeRoundedSettings02,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(shellTabProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: currentTab,
        children: _screens,
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: currentTab,
        onTap: (i) => ref.read(shellTabProvider.notifier).setTab(i),
        tabs: _tabs,
      ),
    );
  }
}

// ── Bottom nav bar ────────────────────────────────────────────────────────────

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.currentIndex,
    required this.onTap,
    required this.tabs,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<_TabItem> tabs;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(tabs.length, (i) {
              final tab      = tabs[i];
              final selected = i == currentIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            selected ? tab.activeIcon : tab.icon,
                            key: ValueKey(selected),
                            size: 22,
                            color: selected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                        AppSpacing.gapXs,
                        Text(
                          tab.label,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 10,
                            color: selected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Tab item model ────────────────────────────────────────────────────────────

class _TabItem {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}