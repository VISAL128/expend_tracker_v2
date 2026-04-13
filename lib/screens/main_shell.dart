// screens/main_shell.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants/app_routes.dart';
import '../core/localization/s.dart';
import 'budget/budget_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'transaction/history_screen.dart';
import 'settings/settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // 4 tabs — FAB counts as the 5th visible element
  static const _screens = [
    DashboardScreen(),
    HistoryScreen(),
    BudgetScreen(),
    SettingsScreen(),
  ];

  List<_NavItem> get _navItems => [
        _NavItem(
          icon: Icons.home_outlined,
          label: S.current.navDashboard,
        ),
        _NavItem(
          icon: Icons.receipt_long_outlined,
          label: S.current.navTransactions,
        ),
        _NavItem(
          icon: Icons.account_balance_wallet_outlined,
          label: S.current.budget,
        ),
        _NavItem(
          icon: Icons.settings_outlined,
          label: S.current.settings,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _currentIndex, children: _screens),
      floatingActionButton: _buildFab(context, cs),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildBottomBar(context, cs),
    );
  }

  Widget _buildFab(BuildContext context, ColorScheme cs) {
    return FloatingActionButton(
      onPressed: () => context.push(AppRoutes.addTransaction),
      backgroundColor: cs.primary,
      foregroundColor: Colors.white,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: const Icon(Icons.add_outlined, size: 30),
    );
  }

  Widget _buildBottomBar(BuildContext context, ColorScheme cs) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, (bottomPadding > 0 ? bottomPadding : 16)),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 24,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            ..._buildNavItems(cs, [0, 1]),
            // Centre gap for FAB
            const SizedBox(width: 72),
            ..._buildNavItems(cs, [2, 3]),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildNavItems(ColorScheme cs, List<int> indices) {
    return indices.map((i) {
      final item     = _navItems[i];
      final isActive = _currentIndex == i;

      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _currentIndex = i),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: isActive ? 16 : 0,
                  vertical: isActive ? 5 : 0,
                ),
                decoration: BoxDecoration(
                  color: isActive ? cs.primaryContainer : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  item.icon,
                  color: isActive ? cs.primary : cs.onSurfaceVariant,
                  size: 22,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                item.label,
                style: GoogleFonts.battambang(
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                  color: isActive ? cs.primary : cs.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }).toList();
  }
}

class _NavItem {
  final IconData icon;
  final String   label;
  const _NavItem({required this.icon, required this.label});
}
