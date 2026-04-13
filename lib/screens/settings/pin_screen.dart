// screens/settings/pin_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import '../../core/localization/s.dart';

enum PinMode { set, confirm, verify }

class PinScreen extends StatefulWidget {
  final PinMode mode;
  final VoidCallback? onSuccess;

  const PinScreen({super.key, this.mode = PinMode.set, this.onSuccess});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  static const _pinKey        = 'user_pin';
  static const _biometricKey  = 'biometric_enabled';
  static const _pinLength     = 4;

  final _localAuth = LocalAuthentication();

  String  _entered      = '';
  String  _firstPin     = '';
  PinMode _currentMode  = PinMode.set;
  String? _errorMessage;
  bool    _biometricAvailable = false;
  bool    _biometricEnabled   = false;

  @override
  void initState() {
    super.initState();
    _currentMode = widget.mode;
    if (widget.mode == PinMode.verify) {
      _checkBiometric();
    }
  }

  // ── Biometric ─────────────────────────────────────

  Future<void> _checkBiometric() async {
    final prefs     = await SharedPreferences.getInstance();
    final enabled   = prefs.getBool(_biometricKey) ?? false;
    final available = await _localAuth.canCheckBiometrics ||
        await _localAuth.isDeviceSupported();

    if (!mounted) return;
    setState(() {
      _biometricAvailable = available;
      _biometricEnabled   = enabled;
    });

    // Auto-trigger if biometric is ready
    if (available && enabled) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) _authenticateWithBiometric();
    }
  }

  Future<void> _authenticateWithBiometric() async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: S.current.biometricReason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
      if (authenticated && mounted) {
        widget.onSuccess?.call();
        context.pop();
      }
    } catch (_) {
      // Biometric failed or cancelled — user can enter PIN manually
    }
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
          _firstPin    = _entered;
          _entered     = '';
          _currentMode = PinMode.confirm;
        });

      case PinMode.confirm:
        if (_entered == _firstPin) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_pinKey, _entered);
          if (!mounted) return;
          _showSuccess(S.current.pinSaved);
          await Future.delayed(const Duration(milliseconds: 800));
          if (mounted) context.pop();
        } else {
          setState(() {
            _errorMessage = S.current.pinMismatch;
            _entered      = '';
            _firstPin     = '';
            _currentMode  = PinMode.set;
          });
        }

      case PinMode.verify:
        final prefs = await SharedPreferences.getInstance();
        final saved = prefs.getString(_pinKey);
        if (_entered == saved) {
          widget.onSuccess?.call();
          if (mounted) context.pop();
        } else {
          setState(() {
            _errorMessage = S.current.pinMismatch;
            _entered      = '';
          });
        }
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
    final cs = Theme.of(context).colorScheme;
    final title = switch (_currentMode) {
      PinMode.set     => S.current.setPIN,
      PinMode.confirm => S.current.confirmPIN,
      PinMode.verify  => S.current.enterPIN,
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

            // ── Biometric button (verify mode only) ───────
            if (_currentMode == PinMode.verify &&
                _biometricAvailable &&
                _biometricEnabled) ...[
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _authenticateWithBiometric,
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.fingerprint_outlined,
                        color: cs.primary,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      S.current.useBiometric,
                      style: GoogleFonts.battambang(
                        fontSize: 12,
                        color: cs.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],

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
