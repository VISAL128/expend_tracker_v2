// widgets/cards/debt_card.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/debt_model.dart';
import '../../models/transaction_model.dart';

class DebtCard extends StatelessWidget {
  final DebtModel debt;
  final VoidCallback? onMarkPaid;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const DebtCard({
    super.key,
    required this.debt,
    this.onMarkPaid,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final card = _buildCard(context);
    if (onDelete == null) return card;

    return Dismissible(
      key: ValueKey(debt.id),
      direction: DismissDirection.endToStart,
      background: _buildDismissBackground(),
      confirmDismiss: (_) async {
        onDelete!();
        return false;
      },
      child: card,
    );
  }

  Widget _buildCard(BuildContext context) {
    final isOverdue =
        !debt.isPaid && debt.dueDate.isBefore(DateTime.now());
    final isIOwe = debt.type == DebtType.iOwe;
    final badgeColor = isIOwe ? AppColors.debtIOwe : AppColors.debtTheyOwe;
    final badgeLabel = isIOwe ? AppStrings.iOwe : AppStrings.theyOwe;
    final currencySymbol = debt.currency == Currency.usd
        ? AppStrings.currencySymbolUsd
        : AppStrings.currencySymbolKhr;

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: debt.isPaid ? 0.55 : 1.0,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: isOverdue
                ? Border.all(color: AppColors.expense.withValues(alpha: 0.4))
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top row: avatar + name + badge ──────────
                Row(
                  children: [
                    _buildAvatar(badgeColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            debt.personName,
                            style: GoogleFonts.notoSansKhmer(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          _buildBadge(badgeColor, badgeLabel),
                        ],
                      ),
                    ),
                    // ── Amount ──────────────────────────────
                    Text(
                      '$currencySymbol${debt.amount.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: badgeColor,
                        decoration: debt.isPaid
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 10),

                // ── Bottom row: due date + action ────────────
                Row(
                  children: [
                    Icon(
                      isOverdue
                          ? Icons.warning_amber_outlined
                          : Icons.calendar_today_outlined,
                      size: 14,
                      color: isOverdue
                          ? AppColors.expense
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('dd MMM yyyy').format(debt.dueDate),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isOverdue
                            ? AppColors.expense
                            : AppColors.textSecondary,
                        fontWeight: isOverdue
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    if (isOverdue) ...[
                      const SizedBox(width: 4),
                      Text(
                        '· ${AppStrings.overdue}',
                        style: GoogleFonts.notoSansKhmer(
                          fontSize: 11,
                          color: AppColors.expense,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (!debt.isPaid && onMarkPaid != null)
                      _buildMarkPaidButton(context),
                    if (debt.isPaid)
                      _buildPaidChip(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(Color color) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          debt.personName.isNotEmpty
              ? debt.personName[0].toUpperCase()
              : '?',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: GoogleFonts.notoSansKhmer(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildMarkPaidButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onMarkPaid,
      icon: const Icon(Icons.check_circle_outline, size: 14),
      label: Text(
        AppStrings.markAsPaid,
        style: GoogleFonts.notoSansKhmer(fontSize: 11),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.income,
        side: const BorderSide(color: AppColors.income),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildPaidChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.income.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        AppStrings.paid,
        style: GoogleFonts.notoSansKhmer(
          fontSize: 11,
          color: AppColors.income,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDismissBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.expense.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.delete_outline_outlined, color: AppColors.expense),
    );
  }
}
