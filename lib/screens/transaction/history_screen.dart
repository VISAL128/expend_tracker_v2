// screens/transaction/history_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/animations/fade_slide_in.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/sheets/transaction_detail_sheet.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'all';
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  List<(String, String)> get _filters => [
        ('all', AppStrings.filterAll),
        ('month', AppStrings.filterMonth),
        ('week', AppStrings.filterWeek),
        ('today', AppStrings.filterToday),
      ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<TransactionModel> _applyFilter(List<TransactionModel> all) {
    final now = DateTime.now();
    List<TransactionModel> filtered;
    switch (_filter) {
      case 'today':
        filtered = all
            .where((t) =>
                t.date.year == now.year &&
                t.date.month == now.month &&
                t.date.day == now.day)
            .toList();
      case 'week':
        final weekAgo = now.subtract(const Duration(days: 7));
        filtered = all.where((t) => t.date.isAfter(weekAgo)).toList();
      case 'month':
        filtered = all
            .where((t) =>
                t.date.year == now.year && t.date.month == now.month)
            .toList();
      default:
        filtered = all;
    }
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((t) =>
              (t.note ?? '').toLowerCase().contains(_searchQuery) ||
              t.amount.toString().contains(_searchQuery))
          .toList();
    }
    return filtered;
  }

  Future<void> _onDelete(TransactionModel txn) async {
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;
    await context.read<TransactionProvider>().delete(auth.userId!, txn.id);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(
          AppStrings.allTransactions,
          style: GoogleFonts.battambang(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_outlined, color: cs.primary),
            onPressed: () => context.push(AppRoutes.addTransaction),
          ),
        ],
      ),
      body: Consumer2<TransactionProvider, CategoryProvider>(
        builder: (context, txnProvider, catProvider, _) {
          if (txnProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final filtered   = _applyFilter(txnProvider.transactions);
          final totalIncome = filtered
              .where((t) => t.type == TransactionType.income)
              .fold(0.0, (s, t) => s + t.amount);
          final totalExpense = filtered
              .where((t) => t.type == TransactionType.expense)
              .fold(0.0, (s, t) => s + t.amount);

          return Column(
            children: [
              // ── Search bar ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) =>
                      setState(() => _searchQuery = v.toLowerCase()),
                  style: const TextStyle(fontFamily: 'Roboto', fontSize: 14),
                  decoration: InputDecoration(
                    hintText: AppStrings.search,
                    hintStyle: GoogleFonts.battambang(fontSize: 14),
                    prefixIcon:
                        Icon(Icons.search_outlined, color: cs.onSurfaceVariant, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear_outlined,
                                color: cs.onSurfaceVariant, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
              ),

              // ── Filter chips ─────────────────────────────────
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: _filters.map((f) {
                    final selected = _filter == f.$1;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _filter = f.$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 7),
                          decoration: BoxDecoration(
                            color: selected
                                ? cs.primary
                                : cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            f.$2,
                            style: GoogleFonts.battambang(
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: selected ? cs.onPrimary : cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // ── Summary strip ────────────────────────────────
              if (filtered.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      _SummaryChip(
                        label: AppStrings.income,
                        amount: totalIncome,
                        color: AppColors.income,
                        icon: Icons.arrow_upward_outlined,
                        cs: cs,
                      ),
                      const SizedBox(width: 10),
                      _SummaryChip(
                        label: AppStrings.expense,
                        amount: totalExpense,
                        color: AppColors.expense,
                        icon: Icons.arrow_downward_outlined,
                        cs: cs,
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 10),

              // ── Transaction list ─────────────────────────────
              Expanded(
                child: filtered.isEmpty
                    ? AppEmptyState(
                        message: AppStrings.noTransactions,
                        emoji: '📭',
                        actionLabel: AppStrings.addTransaction,
                        onAction: () =>
                            context.push(AppRoutes.addTransaction),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final txn = filtered[i];
                          final cat = catProvider.getById(txn.categoryId);
                          final isIncome =
                              txn.type == TransactionType.income;
                          final color = isIncome
                              ? AppColors.income
                              : AppColors.expense;

                          return FadeSlideIn(
                            delay: Duration(milliseconds: i * 30),
                            child: Dismissible(
                              key: Key(txn.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: cs.errorContainer,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(Icons.delete_outline_outlined,
                                    color: cs.onErrorContainer),
                              ),
                              onDismissed: (_) => _onDelete(txn),
                              child: GestureDetector(
                                onTap: () => showTransactionDetailSheet(
                                  context,
                                  transaction: txn,
                                  category: cat,
                                  onDelete: () => _onDelete(txn),
                                ),
                                child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: cs.surface,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    // Category icon
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.1),
                                        borderRadius:
                                            BorderRadius.circular(13),
                                      ),
                                      child: Center(
                                        child: Text(
                                          cat?.icon ??
                                              (isIncome ? '💰' : '💸'),
                                          style: const TextStyle(
                                              fontSize: 20),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // Details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            cat?.nameKh ??
                                                AppStrings.catOther,
                                            style: GoogleFonts.battambang(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: cs.onSurface,
                                            ),
                                          ),
                                          if (txn.note != null &&
                                              txn.note!.isNotEmpty)
                                            Text(
                                              txn.note!,
                                              style: TextStyle(
                                                fontFamily: 'Roboto',
                                                fontSize: 12,
                                                color: cs.onSurfaceVariant,
                                              ),
                                              maxLines: 1,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                            ),
                                          Text(
                                            DateFormat('dd MMM yyyy')
                                                .format(txn.date),
                                            style: TextStyle(
                                              fontFamily: 'Roboto',
                                              fontSize: 11,
                                              color: cs.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Amount
                                    Text(
                                      '${isIncome ? '+' : '-'}\$${txn.amount.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ),  // GestureDetector
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String    label;
  final double    amount;
  final Color     color;
  final IconData  icon;
  final ColorScheme cs;

  const _SummaryChip({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.battambang(
                      fontSize: 10, color: cs.onSurfaceVariant),
                ),
                Text(
                  '\$${amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color,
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
