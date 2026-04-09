// widgets/sheets/transaction_detail_sheet.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../common/confirm_dialog.dart';

Future<void> showTransactionDetailSheet(
  BuildContext context, {
  required TransactionModel transaction,
  required CategoryModel? category,
  required VoidCallback onDelete,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TransactionDetailSheet(
      transaction: transaction,
      category: category,
      onDelete: onDelete,
    ),
  );
}

class _TransactionDetailSheet extends StatelessWidget {
  final TransactionModel transaction;
  final CategoryModel?   category;
  final VoidCallback     onDelete;

  const _TransactionDetailSheet({
    required this.transaction,
    required this.category,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs        = Theme.of(context).colorScheme;
    final isIncome  = transaction.type == TransactionType.income;
    final accent    = isIncome ? AppColors.income : AppColors.expense;
    final symbol    = transaction.currency == Currency.usd
        ? AppStrings.currencySymbolUsd
        : AppStrings.currencySymbolKhr;

    return DraggableScrollableSheet(
      initialChildSize: 0.60,
      minChildSize: 0.60,
      maxChildSize: 0.9,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            // ── Handle ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // ── Title ───────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Text(
                    AppStrings.transactionDetail,
                    style: GoogleFonts.battambang(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close_outlined, color: cs.onSurfaceVariant),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  // ── Amount hero ────────────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: accent.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      children: [
                        // Category icon
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Text(
                              category?.icon ?? '💳',
                              style: const TextStyle(fontSize: 26),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Amount
                        Text(
                          '${isIncome ? '+' : '-'}$symbol${transaction.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Type badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isIncome ? AppStrings.income : AppStrings.expense,
                            style: GoogleFonts.battambang(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Details list ───────────────────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _DetailRow(
                          icon: Icons.category_outlined,
                          label: AppStrings.category,
                          value: category?.nameKh ?? AppStrings.catOther,
                          valueIsKhmer: true,
                          cs: cs,
                        ),
                        _divider(cs),
                        _DetailRow(
                          icon: Icons.calendar_today_outlined,
                          label: AppStrings.date,
                          value: DateFormat('dd MMM yyyy, HH:mm')
                              .format(transaction.date),
                          cs: cs,
                        ),
                        _divider(cs),
                        _DetailRow(
                          icon: Icons.attach_money_outlined,
                          label: AppStrings.currency,
                          value: transaction.currency == Currency.usd
                              ? AppStrings.usd
                              : AppStrings.khr,
                          cs: cs,
                        ),
                        if (transaction.note != null &&
                            transaction.note!.isNotEmpty) ...[
                          _divider(cs),
                          _DetailRow(
                            icon: Icons.notes_outlined,
                            label: AppStrings.note,
                            value: transaction.note!,
                            cs: cs,
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Action buttons ────────────────────────────────────────
                  Row(
                    children: [
                      // Delete
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final confirmed = await showConfirmDialog(
                              context,
                              AppStrings.confirmDelete,
                              isDestructive: true,
                            );
                            if (confirmed && context.mounted) {
                              Navigator.pop(context);
                              onDelete();
                            }
                          },
                          icon: const Icon(Icons.delete_outline_outlined,
                              size: 18),
                          label: Text(
                            AppStrings.delete,
                            style: GoogleFonts.battambang(fontSize: 13),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.expense,
                            side: BorderSide(
                                color: AppColors.expense.withValues(alpha: 0.5)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Edit
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            context.push(AppRoutes.editTransaction
                                .replaceFirst(':id', transaction.id));
                          },
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: Text(
                            AppStrings.edit,
                            style: GoogleFonts.battambang(fontSize: 13),
                          ),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider(ColorScheme cs) => Divider(
        height: 1,
        indent: 16,
        endIndent: 16,
        color: cs.outlineVariant.withValues(alpha: 0.5),
      );
}

// ── Detail row ────────────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  final IconData    icon;
  final String      label;
  final String      value;
  final bool        valueIsKhmer;
  final ColorScheme cs;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueIsKhmer = false,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 18, color: cs.primary),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.battambang(
              fontSize: 13,
              color: cs.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Flexible(
            child: valueIsKhmer
                ? Text(
                    value,
                    style: GoogleFonts.battambang(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                    textAlign: TextAlign.end,
                  )
                : Text(
                    value,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.end,
                  ),
          ),
        ],
      ),
    );
  }
}
