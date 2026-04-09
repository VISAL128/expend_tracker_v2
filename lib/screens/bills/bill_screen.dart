// screens/bills/bill_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../models/bill_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bill_provider.dart';
import '../../widgets/animations/fade_slide_in.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/confirm_dialog.dart';

class BillScreen extends StatefulWidget {
  const BillScreen({super.key});

  @override
  State<BillScreen> createState() => _BillScreenState();
}

class _BillScreenState extends State<BillScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;
    await context.read<BillProvider>().fetchAll(auth.userId!);
  }

  Future<void> _markPaid(BillModel bill) async {
    final confirmed = await showConfirmDialog(
      context,
      AppStrings.confirmPaid,
      confirmLabel: AppStrings.markAsPaidBill,
    );
    if (!confirmed || !mounted) return;
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;
    await context.read<BillProvider>().markPaid(auth.userId!, bill.id);
  }

  Future<void> _delete(BillModel bill) async {
    final confirmed = await showConfirmDialog(
      context,
      AppStrings.confirmDelete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;
    await context.read<BillProvider>().delete(auth.userId!, bill.id);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(
          AppStrings.bills,
          style: GoogleFonts.battambang(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addBill),
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_outlined),
      ),
      body: Consumer<BillProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.bills.isEmpty) {
            return AppEmptyState(
              message: AppStrings.noBills,
              emoji: '🧾',
              actionLabel: AppStrings.addBill,
              onAction: () => context.push(AppRoutes.addBill),
            );
          }

          final overdue  = provider.overdueBills;
          final upcoming = provider.upcomingBills;
          final paid     = provider.bills.where((b) => b.isPaid).toList();
          final other    = provider.bills
              .where((b) =>
                  !b.isPaid &&
                  !overdue.contains(b) &&
                  !upcoming.contains(b))
              .toList();

          // Summary stats
          final totalDue = [
            ...overdue,
            ...upcoming,
            ...other,
          ].fold(0.0, (s, b) => s + b.amount);

          return RefreshIndicator(
            onRefresh: _loadData,
            color: cs.primary,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              children: [
                // ── Stats banner ──────────────────────────────
                _StatsBanner(
                  overdueCount: overdue.length,
                  upcomingCount: upcoming.length,
                  paidCount: paid.length,
                  totalDue: totalDue,
                  cs: cs,
                ),
                const SizedBox(height: 16),

                if (overdue.isNotEmpty) ...[
                  _SectionHeader(
                    label: AppStrings.billOverdue,
                    color: AppColors.expense,
                    count: overdue.length,
                  ),
                  ...overdue.asMap().entries.map((e) => FadeSlideIn(
                        delay: Duration(milliseconds: e.key * 50),
                        child: _BillCard(
                          bill: e.value,
                          cs: cs,
                          onMarkPaid: () => _markPaid(e.value),
                          onDelete: () => _delete(e.value),
                        ),
                      )),
                  const SizedBox(height: 8),
                ],

                if (upcoming.isNotEmpty) ...[
                  _SectionHeader(
                    label: AppStrings.billUpcoming,
                    color: const Color(0xFFF9A825),
                    count: upcoming.length,
                  ),
                  ...upcoming.asMap().entries.map((e) => FadeSlideIn(
                        delay: Duration(milliseconds: e.key * 50),
                        child: _BillCard(
                          bill: e.value,
                          cs: cs,
                          onMarkPaid: () => _markPaid(e.value),
                          onDelete: () => _delete(e.value),
                        ),
                      )),
                  const SizedBox(height: 8),
                ],

                if (other.isNotEmpty) ...[
                  _SectionHeader(
                    label: AppStrings.bills,
                    color: cs.onSurfaceVariant,
                    count: other.length,
                  ),
                  ...other.asMap().entries.map((e) => FadeSlideIn(
                        delay: Duration(milliseconds: e.key * 50),
                        child: _BillCard(
                          bill: e.value,
                          cs: cs,
                          onMarkPaid: () => _markPaid(e.value),
                          onDelete: () => _delete(e.value),
                        ),
                      )),
                  const SizedBox(height: 8),
                ],

                if (paid.isNotEmpty) ...[
                  _SectionHeader(
                    label: AppStrings.billPaid,
                    color: AppColors.income,
                    count: paid.length,
                  ),
                  ...paid.asMap().entries.map((e) => FadeSlideIn(
                        delay: Duration(milliseconds: e.key * 50),
                        child: _BillCard(
                          bill: e.value,
                          cs: cs,
                          onDelete: () => _delete(e.value),
                        ),
                      )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Stats banner ──────────────────────────────────────────────────────────────

class _StatsBanner extends StatelessWidget {
  final int         overdueCount;
  final int         upcomingCount;
  final int         paidCount;
  final double      totalDue;
  final ColorScheme cs;

  const _StatsBanner({
    required this.overdueCount,
    required this.upcomingCount,
    required this.paidCount,
    required this.totalDue,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _Stat(
            value: overdueCount.toString(),
            label: AppStrings.billOverdue,
            color: AppColors.expense,
          ),
          _divider(),
          _Stat(
            value: upcomingCount.toString(),
            label: AppStrings.upcoming,
            color: const Color(0xFFF9A825),
          ),
          _divider(),
          _Stat(
            value: paidCount.toString(),
            label: AppStrings.paid,
            color: AppColors.income,
          ),
          _divider(),
          _Stat(
            value: '\$${totalDue.toStringAsFixed(0)}',
            label: AppStrings.amount,
            color: cs.primary,
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1, height: 36,
        color: Colors.grey.withValues(alpha: 0.15),
        margin: const EdgeInsets.symmetric(horizontal: 8),
      );
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final Color  color;

  const _Stat({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.battambang(
              fontSize: 9,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final Color  color;
  final int    count;

  const _SectionHeader({
    required this.label,
    required this.color,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.battambang(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bill card ─────────────────────────────────────────────────────────────────

class _BillCard extends StatelessWidget {
  final BillModel    bill;
  final ColorScheme  cs;
  final VoidCallback? onMarkPaid;
  final VoidCallback  onDelete;

  const _BillCard({
    required this.bill,
    required this.cs,
    this.onMarkPaid,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isOverdue = !bill.isPaid && bill.dueDate.isBefore(DateTime.now());
    final accentColor = bill.isPaid
        ? AppColors.income
        : isOverdue
            ? AppColors.expense
            : cs.primary;
    final symbol = bill.currency == Currency.usd
        ? AppStrings.currencySymbolUsd
        : AppStrings.currencySymbolKhr;

    return Opacity(
      opacity: bill.isPaid ? 0.6 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: isOverdue
              ? Border.all(color: AppColors.expense.withValues(alpha: 0.35))
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  bill.isPaid
                      ? Icons.check_circle_outline_outlined
                      : isOverdue
                          ? Icons.warning_amber_outlined
                          : Icons.receipt_long_outlined,
                  color: accentColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bill.title,
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            size: 11, color: cs.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('dd MMM yyyy').format(bill.dueDate),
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
                  ],
                ),
              ),

              // Amount + status
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$symbol${bill.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                      decoration:
                          bill.isPaid ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (bill.isPaid)
                    Text(
                      AppStrings.billPaid,
                      style: GoogleFonts.battambang(
                        fontSize: 11,
                        color: AppColors.income,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else if (onMarkPaid != null)
                    GestureDetector(
                      onTap: onMarkPaid,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.income.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          AppStrings.markAsPaidBill,
                          style: GoogleFonts.battambang(
                            fontSize: 10,
                            color: AppColors.income,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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
