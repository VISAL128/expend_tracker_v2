// screens/main_shell.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants/app_routes.dart';
import '../core/constants/app_strings.dart';
import 'dashboard/dashboard_screen.dart';
import 'transaction/history_screen.dart';
import 'debt/debt_screen.dart';
import 'reports/reports_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _screens = [
    DashboardScreen(),
    HistoryScreen(),
    DebtScreen(),
    ReportsScreen(),
  ];

  List<_NavItem> get _navItems => [
        _NavItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home_outlined,
          label: AppStrings.navDashboard,
        ),
        _NavItem(
          icon: Icons.receipt_long_outlined,
          activeIcon: Icons.receipt_long_outlined,
          label: AppStrings.navTransactions,
        ),
        _NavItem(
          icon: Icons.handshake_outlined,
          activeIcon: Icons.handshake_outlined,
          label: AppStrings.navDebt,
        ),
        _NavItem(
          icon: Icons.bar_chart_outlined,
          activeIcon: Icons.bar_chart_outlined,
          label: AppStrings.navReports,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      floatingActionButton: _buildFab(context, cs),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildBottomBar(cs),
    );
  }

  Widget _buildFab(BuildContext context, ColorScheme cs) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: cs.primary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(AppRoutes.addTransaction),
          borderRadius: BorderRadius.circular(18),
          child: const Icon(Icons.add_outlined, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  Widget _buildBottomBar(ColorScheme cs) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 10,
      color: cs.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      child: SizedBox(
        height: 64,
        // decoration: BoxDecoration(
        //   border: Border(top: BorderSide(color: cs.outlineVariant, width: 0.5)),
        // ),
        child: Row(
          children: [
            ..._buildNavItems(cs, [0, 1]),
            const Expanded(child: SizedBox()), // FAB gap
            ..._buildNavItems(cs, [2, 3]),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildNavItems(ColorScheme cs, List<int> indices) {
    return indices.map((i) {
      final item = _navItems[i];
      final isActive = _currentIndex == i;

      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _currentIndex = i),
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: isActive ? 14 : 0,
                    vertical: isActive ? 4 : 0,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? cs.primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isActive ? item.activeIcon : item.icon,
                    color: isActive ? cs.primary : cs.onSurfaceVariant,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 2),
                Expanded(
                  child: Text(
                    item.label,
                    style: GoogleFonts.battambang(
                      fontSize: 10,
                      fontWeight:
                          isActive ? FontWeight.w700 : FontWeight.w400,
                      color: isActive ? cs.primary : cs.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
