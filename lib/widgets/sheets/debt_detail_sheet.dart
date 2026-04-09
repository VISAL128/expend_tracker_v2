// widgets/sheets/debt_detail_sheet.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../models/debt_model.dart';
import '../../models/transaction_model.dart';
import '../common/confirm_dialog.dart';

Future<void> showDebtDetailSheet(
  BuildContext context, {
  required DebtModel debt,
  required VoidCallback onDelete,
  required VoidCallback onMarkPaid,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _DebtDetailSheet(
      debt: debt,
      onDelete: onDelete,
      onMarkPaid: onMarkPaid,
    ),
  );
}

class _DebtDetailSheet extends StatelessWidget {
  final DebtModel    debt;
  final VoidCallback onDelete;
  final VoidCallback onMarkPaid;

  const _DebtDetailSheet({
    required this.debt,
    required this.onDelete,
    required this.onMarkPaid,
  });

  @override
  Widget build(BuildContext context) {
    final cs         = Theme.of(context).colorScheme;
    final isIOwe     = debt.type == DebtType.iOwe;
    final isOverdue  = !debt.isPaid &&
        debt.dueDate.isBefore(DateTime.now());
    final accent     = debt.isPaid
        ? AppColors.income
        : isIOwe
            ? AppColors.expense
            : AppColors.income;
    final symbol     = debt.currency == Currency.usd
        ? AppStrings.currencySymbolUsd
        : AppStrings.currencySymbolKhr;

    // Initials avatar
    final initials = debt.personName.trim().isNotEmpty
        ? debt.personName.trim()[0].toUpperCase()
        : '?';

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.45,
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

            // ── Title row ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Text(
                    AppStrings.debtDetail,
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
                  // ── Hero card ──────────────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: accent.withValues(alpha: 0.15)),
                    ),
                    child: Column(
                      children: [
                        // Avatar
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              initials,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: accent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          debt.personName,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Amount
                        Text(
                          '$symbol${debt.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Type + paid badges
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _Badge(
                              label: isIOwe
                                  ? AppStrings.iOwe
                                  : AppStrings.theyOwe,
                              color: accent,
                            ),
                            if (debt.isPaid) ...[
                              const SizedBox(width: 8),
                              _Badge(
                                label: AppStrings.paid,
                                color: AppColors.income,
                              ),
                            ],
                            if (isOverdue) ...[
                              const SizedBox(width: 8),
                              _Badge(
                                label: AppStrings.overdue,
                                color: AppColors.expense,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Details ────────────────────────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _DetailRow(
                          icon: Icons.calendar_today_outlined,
                          label: AppStrings.dueDate,
                          value: DateFormat('dd MMM yyyy').format(debt.dueDate),
                          cs: cs,
                          valueColor: isOverdue ? AppColors.expense : null,
                        ),
                        _divider(cs),
                        _DetailRow(
                          icon: Icons.attach_money_outlined,
                          label: AppStrings.currency,
                          value: debt.currency == Currency.usd
                              ? AppStrings.usd
                              : AppStrings.khr,
                          cs: cs,
                        ),
                        if (debt.note != null && debt.note!.isNotEmpty) ...[
                          _divider(cs),
                          _DetailRow(
                            icon: Icons.notes_outlined,
                            label: AppStrings.note,
                            value: debt.note!,
                            cs: cs,
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Action buttons ─────────────────────────────────────────
                  // Mark as paid (only if unpaid)
                  if (!debt.isPaid) ...[
                    FilledButton.icon(
                      onPressed: () async {
                        final confirmed = await showConfirmDialog(
                          context,
                          AppStrings.confirmPaid,
                          confirmLabel: AppStrings.markAsPaid,
                        );
                        if (confirmed && context.mounted) {
                          Navigator.pop(context);
                          onMarkPaid();
                        }
                      },
                      icon: const Icon(Icons.check_circle_outline_outlined,
                          size: 18),
                      label: Text(
                        AppStrings.markAsPaid,
                        style: GoogleFonts.battambang(fontSize: 13),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.income,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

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
                                color:
                                    AppColors.expense.withValues(alpha: 0.5)),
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
                            context.push(AppRoutes.editDebt
                                .replaceFirst(':id', debt.id));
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

// ── Helpers ───────────────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  final String label;
  final Color  color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.battambang(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData    icon;
  final String      label;
  final String      value;
  final Color?      valueColor;
  final ColorScheme cs;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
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
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? cs.onSurface,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
