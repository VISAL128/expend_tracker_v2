// screens/debt/edit_debt_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/debt_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/debt_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/amount_input.dart';
import '../../widgets/common/confirm_dialog.dart';

class EditDebtScreen extends StatefulWidget {
  final String debtId;
  const EditDebtScreen({super.key, required this.debtId});

  @override
  State<EditDebtScreen> createState() => _EditDebtScreenState();
}

class _EditDebtScreenState extends State<EditDebtScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  DebtType _type = DebtType.iOwe;
  Currency _currency = Currency.usd;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 30));
  DebtModel? _original;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _load();
      _initialized = true;
    }
  }

  void _load() {
    final debt = context
        .read<DebtProvider>()
        .debts
        .where((d) => d.id == widget.debtId)
        .firstOrNull;
    if (debt != null) {
      _original = debt;
      _nameCtrl.text = debt.personName;
      _amountCtrl.text = debt.amount.toStringAsFixed(2);
      _noteCtrl.text = debt.note ?? '';
      _type = debt.type;
      _currency = debt.currency;
      _dueDate = debt.dueDate;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context)
              .colorScheme
              .copyWith(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    if (_original == null || !_formKey.currentState!.validate()) return;

    final updated = DebtModel(
      id: _original!.id,
      personName: _nameCtrl.text.trim(),
      amount: double.parse(_amountCtrl.text),
      currency: _currency,
      type: _type,
      dueDate: _dueDate,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      isPaid: _original!.isPaid,
      userId: _original!.userId,
    );

    await context.read<DebtProvider>().update(updated);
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
    await context.read<DebtProvider>().delete(auth.userId!, _original!.id);
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.editDebt,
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
              style: GoogleFonts.notoSansKhmer()));
    }

    return Consumer<DebtProvider>(
      builder: (context, provider, _) {
        return Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTypeToggle(),
                      const SizedBox(height: 20),
                      AmountInput(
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
                      const SizedBox(height: 20),
                      AppTextField(
                        label: AppStrings.personName,
                        controller: _nameCtrl,
                        prefix:
                            const Icon(Icons.person_outline, size: 20),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return AppStrings.fieldRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        label: AppStrings.dueDate,
                        controller: TextEditingController(
                            text: DateFormat('dd MMM yyyy')
                                .format(_dueDate)),
                        readOnly: true,
                        onTap: _pickDate,
                        prefix: const Icon(
                            Icons.calendar_today_outlined,
                            size: 20),
                        suffix:
                            const Icon(Icons.arrow_drop_down_outlined, size: 20),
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
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: AppButton(
                  label: AppStrings.save,
                  onTap: _save,
                  isLoading: provider.isLoading,
                  color: _type == DebtType.iOwe
                      ? AppColors.debtIOwe
                      : AppColors.debtTheyOwe,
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
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _typeBtn(DebtType.iOwe, AppStrings.iOwe, AppColors.debtIOwe),
          _typeBtn(DebtType.theyOwe, AppStrings.theyOwe,
              AppColors.debtTheyOwe),
        ],
      ),
    );
  }

  Widget _typeBtn(DebtType type, String label, Color color) {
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
