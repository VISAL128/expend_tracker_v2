// screens/transaction/edit_transaction_screen.dart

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
import '../../widgets/common/amount_input.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/category_selector.dart';
import '../../widgets/common/confirm_dialog.dart';

class EditTransactionScreen extends StatefulWidget {
  final String transactionId;
  const EditTransactionScreen({super.key, required this.transactionId});

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  // ── State ─────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  TransactionType _type = TransactionType.expense;
  Currency _currency = Currency.usd;
  DateTime _date = DateTime.now();
  String? _selectedCategoryId;
  TransactionModel? _original;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _loadTransaction();
      _initialized = true;
    }
  }

  void _loadTransaction() {
    final provider = context.read<TransactionProvider>();
    final txn = provider.transactions
        .where((t) => t.id == widget.transactionId)
        .firstOrNull;
    if (txn != null) {
      _original = txn;
      _amountCtrl.text = txn.amount.toStringAsFixed(2);
      _noteCtrl.text = txn.note ?? '';
      _type = txn.type;
      _currency = txn.currency;
      _date = txn.date;
      _selectedCategoryId = txn.categoryId;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  // ── Actions ──────────────────────────────────────
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme:
              Theme.of(context).colorScheme.copyWith(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (_original == null) return;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) return;

    final updated = TransactionModel(
      id: _original!.id,
      amount: double.parse(_amountCtrl.text),
      type: _type,
      categoryId: _selectedCategoryId!,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      date: _date,
      currency: _currency,
      userId: _original!.userId,
    );

    await context.read<TransactionProvider>().update(updated);
    if (!mounted) return;
    context.pop();
  }

  Future<void> _delete() async {
    final confirmed = await showConfirmDialog(
      context,
      AppStrings.confirmDelete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final auth = context.read<AuthProvider>();
    if (auth.userId == null || _original == null) return;
    await context
        .read<TransactionProvider>()
        .delete(auth.userId!, _original!.id);
    if (!mounted) return;
    context.pop();
  }

  // ── Build ─────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(AppStrings.editTransaction,
            style: GoogleFonts.notoSansKhmer(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.close_outlined),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_outlined,
                color: AppColors.expense),
            onPressed: _delete,
          ),
        ],
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_original == null) {
      return Center(
        child: Text(AppStrings.noData,
            style: GoogleFonts.notoSansKhmer()),
      );
    }

    return Consumer2<TransactionProvider, CategoryProvider>(
      builder: (context, txnProvider, catProvider, _) {
        return Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTypeToggle(),
                      const SizedBox(height: 20),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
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

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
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
                      const SizedBox(height: 10),
                      CategorySelector(
                        categories: catProvider.categories,
                        selectedId: _selectedCategoryId,
                        onSelect: (id) =>
                            setState(() => _selectedCategoryId = id),
                      ),
                      const SizedBox(height: 24),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            AppTextField(
                              label: AppStrings.date,
                              controller: TextEditingController(
                                  text: DateFormat('dd MMM yyyy')
                                      .format(_date)),
                              readOnly: true,
                              onTap: _pickDate,
                              prefix: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 20),
                              suffix:
                                  const Icon(Icons.arrow_drop_down_outlined),
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: AppStrings.note,
                              controller: _noteCtrl,
                              maxLines: 2,
                              prefix:
                                  const Icon(Icons.notes_outlined, size: 20),
                            ),
                          ],
                        ),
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
                  isLoading: txnProvider.isLoading,
                  color: _type == TransactionType.expense
                      ? AppColors.expense
                      : AppColors.income,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTypeToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _typeButton(TransactionType.expense, AppStrings.expense,
              AppColors.expense),
          _typeButton(TransactionType.income, AppStrings.income,
              AppColors.income),
        ],
      ),
    );
  }

  Widget _typeButton(TransactionType type, String label, Color color) {
    final isSelected = _type == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _type = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSansKhmer(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
