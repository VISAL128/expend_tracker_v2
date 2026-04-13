// screens/budget/budget_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/localization/s.dart';
import '../../models/budget_model.dart';
import '../../models/category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/animations/fade_slide_in.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/confirm_dialog.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;
    await context.read<BudgetProvider>().fetchAll(auth.userId!);
  }

  void _showOptions(
    BuildContext context,
    BudgetModel budget,
    double spent,
    CategoryModel? category,
    DateTime now,
  ) {
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daily  = daysInMonth > 0 ? budget.limit / daysInMonth : 0.0;
    final weekly = daily * 7;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => _BudgetOptionsSheet(
        budget: budget,
        category: category,
        spent: spent,
        daily: daily,
        weekly: weekly,
        onEdit: () {
          Navigator.pop(sheetCtx);
          context.push('${AppRoutes.addBudget}?id=${budget.id}');
        },
        onDelete: () async {
          Navigator.pop(sheetCtx);
          final ok = await showConfirmDialog(
            context,
            S.current.confirmDelete,
            isDestructive: true,
          );
          if (ok && context.mounted) {
            final auth = context.read<AuthProvider>();
            await context
                .read<BudgetProvider>()
                .delete(auth.userId!, budget.id);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(
          S.current.budget,
          style: GoogleFonts.battambang(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_outlined, color: cs.primary),
            onPressed: () => context.push(AppRoutes.addBudget),
            tooltip: S.current.setBudget,
          ),
        ],
      ),
      body: Consumer3<BudgetProvider, TransactionProvider, CategoryProvider>(
        builder: (context, budgetProvider, txnProvider, catProvider, _) {
          if (budgetProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final now     = DateTime.now();
          final budgets = budgetProvider.budgets
              .where((b) => b.month == now.month && b.year == now.year)
              .toList();

          if (budgets.isEmpty) {
            return AppEmptyState(
              message: S.current.noBudgets,
              emoji: '💰',
              actionLabel: S.current.setBudget,
              onAction: () => context.push(AppRoutes.addBudget),
            );
          }

          final overall    = budgets.where((b) => b.categoryId == null).firstOrNull;
          final catBudgets = budgets.where((b) => b.categoryId != null).toList();

          return RefreshIndicator(
            onRefresh: _loadData,
            color: cs.primary,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                // ── Month header ──────────────────────────────
                _MonthHeader(now: now, cs: cs),
                const SizedBox(height: 16),

                // ── Overall budget ────────────────────────────
                if (overall != null) ...[
                  FadeSlideIn(
                    child: _BudgetCard(
                      budget: overall,
                      category: null,
                      spent: _spentFor(overall, txnProvider, now),
                      cs: cs,
                      onTap: () => _showOptions(
                        context,
                        overall,
                        _spentFor(overall, txnProvider, now),
                        null,
                        now,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // ── Category budgets ──────────────────────────
                if (catBudgets.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      S.current.categoryBreakdown,
                      style: GoogleFonts.battambang(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  ...catBudgets.asMap().entries.map((e) {
                    final b   = e.value;
                    final cat = catProvider.getById(b.categoryId!);
                    return FadeSlideIn(
                      delay: Duration(milliseconds: 60 + e.key * 50),
                      child: _BudgetCard(
                        budget: b,
                        category: cat,
                        spent: _spentFor(b, txnProvider, now),
                        cs: cs,
                        onTap: () => _showOptions(
                          context,
                          b,
                          _spentFor(b, txnProvider, now),
                          cat,
                          now,
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  double _spentFor(BudgetModel b, TransactionProvider txn, DateTime now) {
    return txn.transactions
        .where((t) =>
            t.date.month == now.month &&
            t.date.year == now.year &&
            (b.categoryId == null || t.categoryId == b.categoryId))
        .fold(0.0, (s, t) => s + t.amount);
  }
}

// ── Month header ──────────────────────────────────────────────────────────────

class _MonthHeader extends StatelessWidget {
  final DateTime    now;
  final ColorScheme cs;

  const _MonthHeader({required this.now, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_month_outlined, color: cs.primary, size: 18),
          const SizedBox(width: 10),
          Text(
            DateFormat('MMMM yyyy').format(now),
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            S.current.monthlyBudget,
            style: GoogleFonts.battambang(
              fontSize: 12,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Budget card ───────────────────────────────────────────────────────────────

class _BudgetCard extends StatelessWidget {
  final BudgetModel      budget;
  final CategoryModel?   category;
  final double           spent;
  final ColorScheme      cs;
  final VoidCallback     onTap;

  const _BudgetCard({
    required this.budget,
    required this.category,
    required this.spent,
    required this.cs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pct      = budget.limit > 0
        ? (spent / budget.limit).clamp(0.0, 1.0)
        : 0.0;
    final exceeded = spent > budget.limit;
    final remaining = (budget.limit - spent).clamp(0.0, double.infinity);

    final barColor = exceeded
        ? AppColors.expense
        : pct > 0.8
            ? const Color(0xFFF9A825)
            : AppColors.income;

    final isOverall = category == null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(18),
          border: exceeded
              ? Border.all(color: AppColors.expense.withValues(alpha: 0.35))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title row
            Row(
              children: [
                if (isOverall)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.account_balance_wallet_outlined,
                        color: cs.primary, size: 20),
                  )
                else
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        category?.icon ?? '💳',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOverall
                            ? S.current.overall
                            : (category?.nameKh ?? S.current.catOther),
                        style: GoogleFonts.battambang(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        '${S.current.spent}: \$${spent.toStringAsFixed(2)} / \$${budget.limit.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                // Remaining / exceeded badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: exceeded
                        ? AppColors.expense.withValues(alpha: 0.1)
                        : AppColors.income.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    exceeded
                        ? S.current.budgetExceeded
                        : '\$${remaining.toStringAsFixed(0)}',
                    style: GoogleFonts.battambang(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: exceeded ? AppColors.expense : AppColors.income,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Progress bar
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: pct),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOut,
              builder: (_, val, __) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: val,
                    minHeight: 8,
                    backgroundColor: cs.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation(barColor),
                  ),
                );
              },
            ),

            const SizedBox(height: 6),

            // Percentage label
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.current.budgetUsed,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 11,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${(pct * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: barColor,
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

// ── Budget options bottom sheet ───────────────────────────────────────────────

class _BudgetOptionsSheet extends StatelessWidget {
  final BudgetModel    budget;
  final CategoryModel? category;
  final double         spent;
  final double         daily;
  final double         weekly;
  final VoidCallback   onEdit;
  final VoidCallback   onDelete;

  const _BudgetOptionsSheet({
    required this.budget,
    required this.category,
    required this.spent,
    required this.daily,
    required this.weekly,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs        = Theme.of(context).colorScheme;
    final isOverall = category == null;
    final exceeded  = spent > budget.limit;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Handle ───────────────────────────────────────
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Title row ─────────────────────────────────────
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isOverall
                        ? cs.primaryContainer
                        : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: isOverall
                      ? Icon(Icons.account_balance_wallet_outlined,
                          color: cs.primary, size: 22)
                      : Center(
                          child: Text(
                            category?.icon ?? '💳',
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOverall
                            ? S.current.overall
                            : (category?.nameKh ?? S.current.catOther),
                        style: GoogleFonts.battambang(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        '${S.current.spent}: \$${spent.toStringAsFixed(2)} / \$${budget.limit.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: exceeded
                        ? AppColors.expense.withValues(alpha: 0.1)
                        : AppColors.income.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    exceeded
                        ? S.current.budgetExceeded
                        : '\$${(budget.limit - spent).clamp(0, double.infinity).toStringAsFixed(0)}',
                    style: GoogleFonts.battambang(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: exceeded
                          ? AppColors.expense
                          : AppColors.income,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Divider(color: cs.outlineVariant),
            const SizedBox(height: 12),

            // ── Daily / Weekly stats ──────────────────────────
            Row(
              children: [
                Expanded(
                  child: _SheetStatChip(
                    icon: Icons.today_outlined,
                    label: S.current.daily,
                    amount: daily,
                    cs: cs,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SheetStatChip(
                    icon: Icons.date_range_outlined,
                    label: S.current.weekly,
                    amount: weekly,
                    cs: cs,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Action buttons ────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: Text(S.current.delete),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.expense,
                      side: BorderSide(
                          color: AppColors.expense.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      textStyle:
                          GoogleFonts.notoSansKhmer(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(S.current.edit),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      textStyle:
                          GoogleFonts.notoSansKhmer(fontWeight: FontWeight.w600),
                    ),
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

class _SheetStatChip extends StatelessWidget {
  final IconData    icon;
  final String      label;
  final double      amount;
  final ColorScheme cs;

  const _SheetStatChip({
    required this.icon,
    required this.label,
    required this.amount,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: cs.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.notoSansKhmer(
                    fontSize: 11,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                Text(
                  '\$${amount.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
