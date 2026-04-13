// screens/settings/currency_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import '../../core/localization/s.dart';
import '../../widgets/common/app_button.dart';

class CurrencySettingsScreen extends StatefulWidget {
  const CurrencySettingsScreen({super.key});

  @override
  State<CurrencySettingsScreen> createState() =>
      _CurrencySettingsScreenState();
}

class _CurrencySettingsScreenState extends State<CurrencySettingsScreen> {
  static const _rateKey = 'exchange_rate';
  static const _currencyKey = 'default_currency';

  bool _useUsd = true;
  final _rateCtrl = TextEditingController(text: '4000');
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _rateCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _useUsd = prefs.getString(_currencyKey) != 'khr';
      _rateCtrl.text = prefs.getString(_rateKey) ?? '4000';
    });
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, _useUsd ? 'usd' : 'khr');
    await prefs.setString(_rateKey, _rateCtrl.text);
    setState(() => _isLoading = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(S.current.success,
            style: GoogleFonts.notoSansKhmer()),
        backgroundColor: AppColors.income,
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.current.currency,
            style: GoogleFonts.notoSansKhmer(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_outlined),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Default currency ──────────────────────────
              Text(
                S.current.currency,
                style: GoogleFonts.notoSansKhmer(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),

              _currencyOption(
                label: S.current.usd,
                subtitle: S.current.currencySymbolUsd,
                isSelected: _useUsd,
                onTap: () => setState(() => _useUsd = true),
              ),
              const SizedBox(height: 10),
              _currencyOption(
                label: S.current.khr,
                subtitle: S.current.currencySymbolKhr,
                isSelected: !_useUsd,
                onTap: () => setState(() => _useUsd = false),
              ),

              const SizedBox(height: 28),

              // ── Exchange rate ─────────────────────────────
              Text(
                S.current.exchangeRate,
                style: GoogleFonts.notoSansKhmer(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                S.current.rateExample,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _rateCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: InputDecoration(
                  labelText: '${S.current.currencySymbolKhr} / ${S.current.currencySymbolUsd}',
                  prefixIcon: const Icon(Icons.currency_exchange_outlined,
                      size: 20),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),

              const Spacer(),

              AppButton(
                label: S.current.save,
                onTap: _save,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _currencyOption({
    required String label,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.08)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                isSelected ? AppColors.primary : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(subtitle,
                style: GoogleFonts.poppins(
                    fontSize: 22, fontWeight: FontWeight.w700,
                    color: isSelected ? AppColors.primary : AppColors.textSecondary)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.notoSansKhmer(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.primary
                      : Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_outline,
                  color: AppColors.primary, size: 22),
          ],
        ),
      ),
    );
  }
}
