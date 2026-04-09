// screens/settings/pin_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

enum PinMode { set, confirm, verify }

class PinScreen extends StatefulWidget {
  final PinMode mode;
  final VoidCallback? onSuccess;

  const PinScreen({super.key, this.mode = PinMode.set, this.onSuccess});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  static const _pinKey = 'user_pin';
  static const _pinLength = 4;

  String _entered = '';
  String _firstPin = '';
  PinMode _currentMode = PinMode.set;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _currentMode = widget.mode;
  }

  // ── Keypad actions ────────────────────────────────
  void _onKey(String digit) {
    if (_entered.length >= _pinLength) return;
    setState(() {
      _entered += digit;
      _errorMessage = null;
    });
    if (_entered.length == _pinLength) {
      Future.delayed(const Duration(milliseconds: 200), _handleComplete);
    }
  }

  void _onDelete() {
    if (_entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  Future<void> _handleComplete() async {
    switch (_currentMode) {
      case PinMode.set:
        setState(() {
          _firstPin = _entered;
          _entered = '';
          _currentMode = PinMode.confirm;
        });
        break;

      case PinMode.confirm:
        if (_entered == _firstPin) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_pinKey, _entered);
          if (!mounted) return;
          _showSuccess(AppStrings.pinSaved);
          await Future.delayed(const Duration(milliseconds: 800));
          if (mounted) context.pop();
        } else {
          setState(() {
            _errorMessage = AppStrings.pinMismatch;
            _entered = '';
            _firstPin = '';
            _currentMode = PinMode.set;
          });
        }
        break;

      case PinMode.verify:
        final prefs = await SharedPreferences.getInstance();
        final saved = prefs.getString(_pinKey);
        if (_entered == saved) {
          widget.onSuccess?.call();
          if (mounted) context.pop();
        } else {
          setState(() {
            _errorMessage = AppStrings.pinMismatch;
            _entered = '';
          });
        }
        break;
    }
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.notoSansKhmer()),
        backgroundColor: AppColors.income,
        duration: const Duration(milliseconds: 700),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final title = switch (_currentMode) {
      PinMode.set => AppStrings.setPIN,
      PinMode.confirm => AppStrings.confirmPIN,
      PinMode.verify => AppStrings.enterPIN,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(title,
            style: GoogleFonts.notoSansKhmer(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.close_outlined),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),

            // ── Lock icon ────────────────────────────────
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lock_outline,
                  color: AppColors.primary, size: 32),
            ),
            const SizedBox(height: 20),

            Text(
              title,
              style: GoogleFonts.notoSansKhmer(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: 32),

            // ── PIN dots ──────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pinLength, (i) {
                final filled = i < _entered.length;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? (_errorMessage != null
                            ? AppColors.expense
                            : AppColors.primary)
                        : Colors.transparent,
                    border: Border.all(
                      color: filled
                          ? (_errorMessage != null
                              ? AppColors.expense
                              : AppColors.primary)
                          : AppColors.divider,
                      width: 2,
                    ),
                  ),
                );
              }),
            ),

            // ── Error ─────────────────────────────────────
            const SizedBox(height: 16),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: GoogleFonts.notoSansKhmer(
                  fontSize: 13,
                  color: AppColors.expense,
                  fontWeight: FontWeight.w500,
                ),
              )
            else
              const SizedBox(height: 20),

            const Spacer(),

            // ── Keypad ────────────────────────────────────
            _buildKeypad(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '⌫'],
    ];

    return Column(
      children: keys.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((k) {
            if (k.isEmpty) return const SizedBox(width: 88, height: 72);
            return _keyButton(k);
          }).toList(),
        );
      }).toList(),
    );
  }

  Widget _keyButton(String key) {
    final isDelete = key == '⌫';
    return GestureDetector(
      onTap: isDelete ? _onDelete : () => _onKey(key),
      child: Container(
        width: 88,
        height: 72,
        alignment: Alignment.center,
        child: isDelete
            ? const Icon(Icons.backspace_outlined,
                size: 22, color: AppColors.textSecondary)
            : Text(
                key,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
      ),
    );
  }
}
