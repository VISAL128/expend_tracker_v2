// screens/budget/set_budget_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/budget_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../widgets/common/amount_input.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/category_selector.dart';
import '../../models/transaction_model.dart';

class SetBudgetScreen extends StatefulWidget {
  const SetBudgetScreen({super.key});

  @override
  State<SetBudgetScreen> createState() => _SetBudgetScreenState();
}

class _SetBudgetScreenState extends State<SetBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();

  String? _selectedCategoryId; // null = overall
  Currency _currency = Currency.usd;
  final DateTime _now = DateTime.now();

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;

    final budget = BudgetModel(
      id: const Uuid().v4(),
      month: _now.month,
      year: _now.year,
      limit: double.parse(_amountCtrl.text),
      categoryId: _selectedCategoryId,
      userId: auth.userId!,
    );

    await context.read<BudgetProvider>().set(budget);
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.setBudget,
            style: GoogleFonts.notoSansKhmer(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.close_outlined),
          onPressed: () => context.pop(),
        ),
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

                      // ── Amount ──────────────────────────────
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        child: AmountInput(
                          controller: _amountCtrl,
                          currency: _currency,
                          onCurrencyToggle: (c) =>
                              setState(() => _currency = c),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return AppStrings.fieldRequired;
                            }
                            if (double.tryParse(v) == null ||
                                double.parse(v) <= 0) {
                              return AppStrings.invalidAmount;
                            }
                            return null;
                          },
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Category label ──────────────────────
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          AppStrings.category,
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
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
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
                                Text('💰',
                                    style:
                                        const TextStyle(fontSize: 16)),
                                const SizedBox(width: 8),
                                Text(
                                  AppStrings.overall,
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
                  label: AppStrings.save,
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
