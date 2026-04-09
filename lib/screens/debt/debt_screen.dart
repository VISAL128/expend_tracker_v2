// screens/debt/debt_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../models/debt_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/debt_provider.dart';
import '../../widgets/animations/fade_slide_in.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/sheets/debt_detail_sheet.dart';

class DebtScreen extends StatefulWidget {
  const DebtScreen({super.key});

  @override
  State<DebtScreen> createState() => _DebtScreenState();
}

class _DebtScreenState extends State<DebtScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;
    await context.read<DebtProvider>().fetchAll(auth.userId!);
  }

  Future<void> _markPaid(DebtModel debt) async {
    final confirmed = await showConfirmDialog(
      context,
      AppStrings.confirmPaid,
      confirmLabel: AppStrings.markAsPaid,
    );
    if (!confirmed || !mounted) return;
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;
    await context.read<DebtProvider>().markPaid(auth.userId!, debt.id);
  }

  Future<void> _delete(DebtModel debt) async {
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;
    await context.read<DebtProvider>().delete(auth.userId!, debt.id);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(
          AppStrings.debt,
          style: GoogleFonts.battambang(fontWeight: FontWeight.w700),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelStyle: GoogleFonts.battambang(fontWeight: FontWeight.w700),
          unselectedLabelStyle:
              GoogleFonts.battambang(fontWeight: FontWeight.w400),
          indicatorColor: cs.primary,
          indicatorWeight: 3,
          labelColor: cs.primary,
          unselectedLabelColor: cs.onSurfaceVariant,
          tabs: [
            Tab(text: AppStrings.iOwe),
            Tab(text: AppStrings.theyOwe),
          ],
        ),
      ),
      floatingActionButton: _Fab(onTap: () => context.push(AppRoutes.addDebt)),
      body: Consumer<DebtProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // ── Summary banner ──────────────────────────────
              _SummaryBanner(provider: provider, cs: cs),

              // ── Tab views ───────────────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _DebtList(
                      debts: provider.iOweList,
                      cs: cs,
                      onMarkPaid: _markPaid,
                      onDelete: _delete,
                      onAdd: () => context.push(AppRoutes.addDebt),
                    ),
                    _DebtList(
                      debts: provider.theyOweList,
                      cs: cs,
                      onMarkPaid: _markPaid,
                      onDelete: _delete,
                      onAdd: () => context.push(AppRoutes.addDebt),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Summary banner ────────────────────────────────────────────────────────────

class _SummaryBanner extends StatelessWidget {
  final DebtProvider provider;
  final ColorScheme  cs;

  const _SummaryBanner({required this.provider, required this.cs});

  @override
  Widget build(BuildContext context) {
    final iOweTotal =
        provider.iOweList.fold(0.0, (s, d) => s + d.amount);
    final theyOweTotal =
        provider.theyOweList.fold(0.0, (s, d) => s + d.amount);
    final net = theyOweTotal - iOweTotal;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.debtIOwe,
              Color.lerp(AppColors.debtIOwe, AppColors.debtTheyOwe, 0.8)!,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.debtIOwe.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _BannerStat(
                    label: AppStrings.iOwe,
                    amount: iOweTotal,
                    icon: Icons.arrow_upward_outlined,
                    iconColor: const Color(0xFFFF8A80),
                  ),
                ),
                Container(
                    width: 1,
                    height: 44,
                    color: Colors.white.withValues(alpha: 0.2)),
                Expanded(
                  child: _BannerStat(
                    label: AppStrings.theyOwe,
                    amount: theyOweTotal,
                    icon: Icons.arrow_downward_outlined,
                    iconColor: const Color(0xFF69F0AE),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 1,
              color: Colors.white.withValues(alpha: 0.15),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  net >= 0 ? 'Net: You receive ' : 'Net: You owe ',
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
                Text(
                  '\$${net.abs().toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerStat extends StatelessWidget {
  final String  label;
  final double  amount;
  final IconData icon;
  final Color   iconColor;

  const _BannerStat({
    required this.label,
    required this.amount,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(height: 4),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.battambang(fontSize: 11, color: Colors.white70),
        ),
      ],
    );
  }
}

// ── Debt list ─────────────────────────────────────────────────────────────────

class _DebtList extends StatelessWidget {
  final List<DebtModel>        debts;
  final ColorScheme            cs;
  final Future<void> Function(DebtModel) onMarkPaid;
  final Future<void> Function(DebtModel) onDelete;
  final VoidCallback           onAdd;

  const _DebtList({
    required this.debts,
    required this.cs,
    required this.onMarkPaid,
    required this.onDelete,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    if (debts.isEmpty) {
      return AppEmptyState(
        message: AppStrings.noDebts,
        emoji: '🤝',
        actionLabel: AppStrings.addDebt,
        onAction: onAdd,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
      itemCount: debts.length,
      itemBuilder: (_, i) => FadeSlideIn(
        delay: Duration(milliseconds: i * 50),
        child: _DebtCard(
          debt: debts[i],
          cs: cs,
          onMarkPaid: () => onMarkPaid(debts[i]),
          onDelete: () => onDelete(debts[i]),
          onTap: () => showDebtDetailSheet(
            context,
            debt: debts[i],
            onDelete: () => onDelete(debts[i]),
            onMarkPaid: () => onMarkPaid(debts[i]),
          ),
        ),
      ),
    );
  }
}

// ── Debt card ─────────────────────────────────────────────────────────────────

class _DebtCard extends StatelessWidget {
  final DebtModel    debt;
  final ColorScheme  cs;
  final VoidCallback onMarkPaid;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _DebtCard({
    required this.debt,
    required this.cs,
    required this.onMarkPaid,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isOverdue =
        !debt.isPaid && debt.dueDate.isBefore(DateTime.now());
    final accentColor = debt.type == DebtType.iOwe
        ? AppColors.debtIOwe
        : AppColors.debtTheyOwe;

    final initials = debt.personName.isNotEmpty
        ? debt.personName[0].toUpperCase()
        : '?';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(18),
          border: isOverdue
              ? Border.all(color: AppColors.expense.withValues(alpha: 0.4))
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Name + date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      debt.personName,
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Due: ${debt.dueDate.day}/${debt.dueDate.month}/${debt.dueDate.year}',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 12,
                        color: isOverdue
                            ? AppColors.expense
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              // Amount + actions
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${debt.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                      decoration:
                          debt.isPaid ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (!debt.isPaid)
                    GestureDetector(
                      onTap: onMarkPaid,
                      child: Text(
                        AppStrings.markAsPaid,
                        style: GoogleFonts.battambang(
                          fontSize: 11,
                          color: AppColors.income,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    Text(
                      AppStrings.paid,
                      style: GoogleFonts.battambang(
                        fontSize: 11,
                        color: AppColors.income,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),

              const SizedBox(width: 4),
              IconButton(
                icon: Icon(Icons.delete_outline_outlined,
                    color: cs.onSurfaceVariant, size: 18),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── FAB ───────────────────────────────────────────────────────────────────────

class _Fab extends StatelessWidget {
  final VoidCallback onTap;
  const _Fab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return FloatingActionButton(
      onPressed: onTap,
      backgroundColor: cs.primary,
      foregroundColor: cs.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Icon(Icons.add_outlined),
    );
  }
}
