// screens/settings/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/debt_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/bill_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/sheets/language_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(
          AppStrings.settings,
          style: GoogleFonts.battambang(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Consumer3<ThemeProvider, AuthProvider, LocaleProvider>(
      builder: (context, theme, auth, locale, _) {
        final cs   = Theme.of(context).colorScheme;
        final user = auth.user;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // ── Profile card ──────────────────────────────
            _profileCard(context, cs, theme, user?.email ?? ''),
            const SizedBox(height: 24),

            // ── Appearance ────────────────────────────────
            _sectionHeader(context, AppStrings.appearance),
            const SizedBox(height: 10),
            _themeModeCard(context, cs, theme),
            const SizedBox(height: 10),
            _colorPickerCard(context, cs, theme),
            const SizedBox(height: 24),

            // ── Language ──────────────────────────────────
            _sectionHeader(context, AppStrings.language),
            const SizedBox(height: 10),
            _tile(
              context, cs,
              icon: Icons.language_outlined,
              label: locale.isKhmer ? AppStrings.khmer : AppStrings.english,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    locale.isKhmer ? '🇰🇭' : '🇺🇸',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_outlined, color: cs.onSurfaceVariant),
                ],
              ),
              onTap: () => showLanguageSheet(context),
            ),
            const SizedBox(height: 24),

            // ── Finance ───────────────────────────────────
            _sectionHeader(context, AppStrings.currency),
            const SizedBox(height: 10),
            _tile(
              context, cs,
              icon: Icons.currency_exchange_outlined,
              label: AppStrings.exchangeRate,
              trailing: Icon(Icons.chevron_right_outlined, color: cs.onSurfaceVariant),
              onTap: () => context.push(AppRoutes.categories),
            ),
            const SizedBox(height: 24),

            // ── Security ──────────────────────────────────
            _sectionHeader(context, AppStrings.pinLock),
            const SizedBox(height: 10),
            _tile(
              context, cs,
              icon: Icons.lock_outline,
              label: AppStrings.setPIN,
              trailing: Icon(Icons.chevron_right_outlined, color: cs.onSurfaceVariant),
              onTap: () => context.push(AppRoutes.profile),
            ),
            const SizedBox(height: 28),

            // ── Logout ────────────────────────────────────
            _logoutButton(context, auth),
          ],
        );
      },
    );
  }

  // ── Profile card ──────────────────────────────────────────────────────────

  Widget _profileCard(BuildContext context, ColorScheme cs,
      ThemeProvider theme, String email) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [theme.seedColor, Color.lerp(theme.seedColor, Colors.black, 0.22)!],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
            ),
            child: const Icon(Icons.person_outlined, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Finance KH',
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email.isNotEmpty ? email : AppStrings.profile,
                  style: GoogleFonts.battambang(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Theme mode ────────────────────────────────────────────────────────────

  Widget _themeModeCard(BuildContext context, ColorScheme cs, ThemeProvider theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.theme,
            style: GoogleFonts.battambang(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _modeChip(
                context, cs, theme,
                mode: ThemeMode.light,
                icon: Icons.light_mode_outlined,
                label: AppStrings.lightMode,
              ),
              const SizedBox(width: 8),
              _modeChip(
                context, cs, theme,
                mode: ThemeMode.dark,
                icon: Icons.dark_mode_outlined,
                label: AppStrings.darkMode,
              ),
              const SizedBox(width: 8),
              _modeChip(
                context, cs, theme,
                mode: ThemeMode.system,
                icon: Icons.brightness_auto_outlined,
                label: AppStrings.systemMode,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _modeChip(BuildContext context, ColorScheme cs, ThemeProvider theme,
      {required ThemeMode mode, required IconData icon, required String label}) {
    final selected = theme.themeMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => theme.setThemeMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? cs.primaryContainer : cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? cs.primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  size: 20,
                  color: selected ? cs.primary : cs.onSurfaceVariant),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.battambang(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? cs.primary : cs.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Color picker ──────────────────────────────────────────────────────────

  static const _presetColors = [
    Color(0xFF1B5E20), // Deep green (default)
    Color(0xFF0D47A1), // Indigo blue
    Color(0xFF4A148C), // Deep purple
    Color(0xFF880E4F), // Deep pink
    Color(0xFFE65100), // Deep orange
    Color(0xFF006064), // Teal
    Color(0xFF37474F), // Blue grey
    Color(0xFF4E342E), // Brown
    Color(0xFF1565C0), // Blue
    Color(0xFF558B2F), // Light green
  ];

  Widget _colorPickerCard(BuildContext context, ColorScheme cs, ThemeProvider theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                AppStrings.themeColor,
                style: GoogleFonts.battambang(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              // Current color preview
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: theme.seedColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.outlineVariant, width: 1.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Preset swatches
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ..._presetColors.map((color) => _colorSwatch(cs, theme, color)),
              // Custom picker button
              _customPickerSwatch(context, cs, theme),
            ],
          ),
        ],
      ),
    );
  }

  Widget _colorSwatch(ColorScheme cs, ThemeProvider theme, Color color) {
    final selected = theme.seedColor.toARGB32() == color.toARGB32();
    return GestureDetector(
      onTap: () => theme.setSeedColor(color),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? cs.onSurface : Colors.transparent,
            width: 2.5,
          ),
          boxShadow: selected
              ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 1)]
              : null,
        ),
        child: selected
            ? const Icon(Icons.check_outlined, color: Colors.white, size: 18)
            : null,
      ),
    );
  }

  Widget _customPickerSwatch(
      BuildContext context, ColorScheme cs, ThemeProvider theme) {
    return GestureDetector(
      onTap: () => _openColorPicker(context, cs, theme),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: cs.outlineVariant, width: 1.5),
          gradient: const SweepGradient(colors: [
            Color(0xFFFF0000), Color(0xFFFFFF00), Color(0xFF00FF00),
            Color(0xFF00FFFF), Color(0xFF0000FF), Color(0xFFFF00FF),
            Color(0xFFFF0000),
          ]),
        ),
        child: const Icon(Icons.add_outlined, color: Colors.white, size: 18),
      ),
    );
  }

  Future<void> _openColorPicker(
      BuildContext context, ColorScheme cs, ThemeProvider theme) async {
    Color picked = theme.seedColor;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          AppStrings.pickColor,
          style: GoogleFonts.battambang(fontWeight: FontWeight.w700),
        ),
        content: SingleChildScrollView(
          child: HueRingPicker(
            pickerColor: picked,
            onColorChanged: (c) => picked = c,
            enableAlpha: false,
            displayThumbColor: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel,
                style: GoogleFonts.battambang()),
          ),
          FilledButton(
            onPressed: () {
              theme.setSeedColor(picked);
              Navigator.pop(context);
            },
            child: Text(AppStrings.save,
                style: GoogleFonts.battambang()),
          ),
        ],
      ),
    );
  }

  // ── Generic tile ──────────────────────────────────────────────────────────

  Widget _sectionHeader(BuildContext context, String label) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: GoogleFonts.battambang(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: cs.onSurfaceVariant,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, ColorScheme cs, {
    required IconData icon,
    required String label,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: cs.primary, size: 18),
        ),
        title: Text(
          label,
          style: GoogleFonts.battambang(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: cs.onSurface,
          ),
        ),
        trailing: trailing,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  Widget _logoutButton(BuildContext context, AuthProvider auth) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.errorContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.error.withValues(alpha: 0.2)),
      ),
      child: ListTile(
        onTap: () => _logout(context, auth),
        leading: Icon(Icons.logout_outlined, color: cs.error),
        title: Text(
          AppStrings.logout,
          style: GoogleFonts.battambang(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: cs.error,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Future<void> _logout(BuildContext context, AuthProvider auth) async {
    final confirmed = await showConfirmDialog(
      context,
      AppStrings.confirmLogout,
      confirmLabel: AppStrings.logout,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    await auth.signOut();

    if (context.mounted) {
      context.read<TransactionProvider>().reset();
      context.read<DebtProvider>().reset();
      context.read<CategoryProvider>().reset();
      context.read<BudgetProvider>().reset();
      context.read<BillProvider>().reset();
      context.go(AppRoutes.login);
    }
  }
}
