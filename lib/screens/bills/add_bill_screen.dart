// screens/bills/add_bill_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/bill_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bill_provider.dart';
import '../../widgets/common/amount_input.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class AddBillScreen extends StatefulWidget {
  const AddBillScreen({super.key});

  @override
  State<AddBillScreen> createState() => _AddBillScreenState();
}

class _AddBillScreenState extends State<AddBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _remindCtrl = TextEditingController(text: '3');

  Currency _currency = Currency.usd;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 30));

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _remindCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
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
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;

    final bill = BillModel(
      id: const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      amount: double.parse(_amountCtrl.text),
      currency: _currency,
      dueDate: _dueDate,
      remindBeforeDays: int.tryParse(_remindCtrl.text) ?? 3,
      userId: auth.userId!,
    );

    await context.read<BillProvider>().add(bill);
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.addBill,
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
    return Consumer<BillProvider>(
      builder: (context, provider, _) {
        return Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // ── Amount ──────────────────────────────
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

                      // ── Title ────────────────────────────────
                      AppTextField(
                        label: AppStrings.billTitle,
                        controller: _titleCtrl,
                        prefix: const Icon(Icons.receipt_long_outlined,
                            size: 20),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return AppStrings.fieldRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // ── Due date ─────────────────────────────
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
                            const Icon(Icons.arrow_drop_down_outlined),
                      ),
                      const SizedBox(height: 14),

                      // ── Remind before days ───────────────────
                      AppTextField(
                        label: AppStrings.remindBefore,
                        controller: _remindCtrl,
                        keyboardType: TextInputType.number,
                        prefix: const Icon(
                            Icons.notifications_outlined,
                            size: 20),
                        suffix: Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Text(
                            AppStrings.remindBeforeDays,
                            style: GoogleFonts.notoSansKhmer(
                                fontSize: 13,
                                color: AppColors.textSecondary),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return AppStrings.fieldRequired;
                          }
                          if (int.tryParse(v) == null) {
                            return AppStrings.invalidAmount;
                          }
                          return null;
                        },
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
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
