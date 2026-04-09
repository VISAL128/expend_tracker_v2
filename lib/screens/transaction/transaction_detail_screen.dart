// screens/transaction/transaction_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/common/confirm_dialog.dart';

class TransactionDetailScreen extends StatelessWidget {
  final String transactionId;

  const TransactionDetailScreen({super.key, required this.transactionId});

  @override
  Widget build(BuildContext context) {
    final txnProvider = context.watch<TransactionProvider>();
    final catProvider = context.watch<CategoryProvider>();

    final txn = txnProvider.transactions
        .where((t) => t.id == transactionId)
        .firstOrNull;

    if (txn == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
            child: Text(AppStrings.noData,
                style: GoogleFonts.notoSansKhmer())),
      );
    }

    final cat = catProvider.getById(txn.categoryId);
    final isIncome = txn.type == TransactionType.income;
    final amountColor = isIncome ? AppColors.income : AppColors.expense;
    final currencySymbol = txn.currency == Currency.usd
        ? AppStrings.currencySymbolUsd
        : AppStrings.currencySymbolKhr;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isIncome ? AppStrings.income : AppStrings.expense,
          style: GoogleFonts.notoSansKhmer(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_outlined),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                context.push('/transactions/edit/${txn.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_outlined,
                color: AppColors.expense),
            onPressed: () => _delete(context, txn),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ── Hero amount card ──────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    vertical: 32, horizontal: 24),
                decoration: BoxDecoration(
                  color: amountColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: amountColor.withValues(alpha: 0.2)),
                ),
                child: Column(
                  children: [
                    if (cat != null)
                      Text(cat.icon,
                          style: const TextStyle(fontSize: 40)),
                    const SizedBox(height: 12),
                    Text(
                      '${isIncome ? '+' : '-'}$currencySymbol${txn.amount.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: amountColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cat?.nameKh ?? AppStrings.catOther,
                      style: GoogleFonts.notoSansKhmer(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Detail rows ───────────────────────────────
              _detailCard(context, [
                _DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: AppStrings.date,
                  value: DateFormat('EEEE, dd MMM yyyy').format(txn.date),
                ),
                _DetailRow(
                  icon: Icons.category_outlined,
                  label: AppStrings.category,
                  value: cat?.nameKh ?? AppStrings.catOther,
                ),
                _DetailRow(
                  icon: Icons.attach_money_outlined,
                  label: AppStrings.currency,
                  value: txn.currency == Currency.usd
                      ? AppStrings.usd
                      : AppStrings.khr,
                ),
                if (txn.note != null && txn.note!.isNotEmpty)
                  _DetailRow(
                    icon: Icons.notes_outlined,
                    label: AppStrings.note,
                    value: txn.note!,
                  ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailCard(BuildContext context, List<_DetailRow> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: rows.asMap().entries.map((e) {
          final isLast = e.key == rows.length - 1;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(e.value.icon,
                        size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.value.label,
                            style: GoogleFonts.notoSansKhmer(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            e.value.value,
                            style: GoogleFonts.notoSansKhmer(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast) const Divider(height: 1, indent: 46),
            ],
          );
        }).toList(),
      ),
    );
  }

  Future<void> _delete(
      BuildContext context, TransactionModel txn) async {
    final confirmed = await showConfirmDialog(
      context,
      AppStrings.confirmDelete,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;
    await context
        .read<TransactionProvider>()
        .delete(auth.userId!, txn.id);
    if (context.mounted) context.pop();
  }
}

class _DetailRow {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow(
      {required this.icon, required this.label, required this.value});
}
