// screens/budget/set_budget_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/localization/s.dart';
import '../../models/budget_model.dart';
import '../../models/transaction_model.dart'; // for Currency enum
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../widgets/common/amount_input.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/category_selector.dart';
import '../../widgets/common/confirm_dialog.dart';

class SetBudgetScreen extends StatefulWidget {
  final String? budgetId;

  const SetBudgetScreen({super.key, this.budgetId});

  bool get isEditing => budgetId != null;

  @override
  State<SetBudgetScreen> createState() => _SetBudgetScreenState();
}

class _SetBudgetScreenState extends State<SetBudgetScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();

  String?  _selectedCategoryId; // null = overall
  Currency _currency = Currency.usd;
  final DateTime _now = DateTime.now();
  BudgetModel? _existingBudget;

  // Days in the current month (e.g. 30 for April)
  late final int _daysInMonth =
      DateTime(_now.year, _now.month + 1, 0).day;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting());
    }
  }

  void _loadExisting() {
    final budgets = context.read<BudgetProvider>().budgets;
    BudgetModel? found;
    try {
      found = budgets.firstWhere((b) => b.id == widget.budgetId);
    } catch (_) {
      found = null;
    }
    if (found != null && mounted) {
      setState(() {
        _existingBudget     = found;
        _amountCtrl.text    = found!.limit.toStringAsFixed(2);
        _selectedCategoryId = found.categoryId;
      });
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  // ── Save / Update ────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;

    final bp = context.read<BudgetProvider>();

    if (_existingBudget != null) {
      final updated = _existingBudget!.copyWith(
        limit:      double.parse(_amountCtrl.text),
        categoryId: _selectedCategoryId,
      );
      await bp.update(updated);
    } else {
      final budget = BudgetModel(
        id:         const Uuid().v4(),
        month:      _now.month,
        year:       _now.year,
        limit:      double.parse(_amountCtrl.text),
        categoryId: _selectedCategoryId,
        userId:     auth.userId!,
      );
      await bp.set(budget);
    }

    if (!mounted) return;
    context.pop();
  }

  // ── Delete ───────────────────────────────────────────────────────────────────

  Future<void> _delete() async {
    if (_existingBudget == null) return;
    final ok = await showConfirmDialog(
      context,
      S.current.confirmDelete,
      isDestructive: true,
    );
    if (!ok || !mounted) return;
    final auth = context.read<AuthProvider>();
    await context.read<BudgetProvider>().delete(
          auth.userId!,
          _existingBudget!.id,
        );
    if (!mounted) return;
    context.pop();
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? S.current.edit : S.current.setBudget,
          style: GoogleFonts.notoSansKhmer(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_outlined),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (widget.isEditing)
            IconButton(
              icon: Icon(Icons.delete_outline, color: AppColors.expense),
              onPressed: _delete,
              tooltip: S.current.delete,
            ),
        ],
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    return Consumer2<BudgetProvider, CategoryProvider>(
      builder: (context, budgetProvider, catProvider, _) {
        return Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Month banner ─────────────────────────
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month_outlined,
                                color: AppColors.primary, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              DateFormat('MMMM yyyy').format(_now),
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ── Amount input ─────────────────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: AmountInput(
                          controller: _amountCtrl,
                          currency: _currency,
                          onCurrencyToggle: (c) =>
                              setState(() => _currency = c),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return S.current.fieldRequired;
                            }
                            if (double.tryParse(v) == null ||
                                double.parse(v) <= 0) {
                              return S.current.invalidAmount;
                            }
                            return null;
                          },
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ── Daily / Weekly allowance chips ────────
                      // Reacts live as user types the budget amount.
                      // daily  = amount ÷ daysInMonth
                      // weekly = daily  × 7
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _amountCtrl,
                          builder: (_, value, __) {
                            final amount =
                                double.tryParse(value.text) ?? 0.0;
                            final daily  = _daysInMonth > 0
                                ? amount / _daysInMonth
                                : 0.0;
                            final weekly = daily * 7;
                            return _AllowanceRow(
                              daily: daily,
                              weekly: weekly,
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Category label ──────────────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          S.current.category,
                          style: GoogleFonts.notoSansKhmer(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.color,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // ── Overall chip ─────────────────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCategoryId = null),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: _selectedCategoryId == null
                                  ? AppColors.primary
                                  : Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _selectedCategoryId == null
                                    ? AppColors.primary
                                    : AppColors.divider,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('💰',
                                    style: TextStyle(fontSize: 16)),
                                const SizedBox(width: 8),
                                Text(
                                  S.current.overall,
                                  style: GoogleFonts.notoSansKhmer(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _selectedCategoryId == null
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ── Categories ──────────────────────────
                      CategorySelector(
                        categories: catProvider.categories,
                        selectedId: _selectedCategoryId,
                        onSelect: (id) =>
                            setState(() => _selectedCategoryId = id),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: AppButton(
                  label: S.current.save,
                  onTap: _save,
                  isLoading: budgetProvider.isLoading,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Daily / Weekly allowance row ──────────────────────────────────────────────

class _AllowanceRow extends StatelessWidget {
  final double daily;
  final double weekly;

  const _AllowanceRow({required this.daily, required this.weekly});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: _AllowanceChip(
            icon: Icons.today_outlined,
            label: S.current.daily,
            amount: daily,
            cs: cs,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _AllowanceChip(
            icon: Icons.date_range_outlined,
            label: S.current.weekly,
            amount: weekly,
            cs: cs,
          ),
        ),
      ],
    );
  }
}

class _AllowanceChip extends StatelessWidget {
  final IconData    icon;
  final String      label;
  final double      amount;
  final ColorScheme cs;

  const _AllowanceChip({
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
