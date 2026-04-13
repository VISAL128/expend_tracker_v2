// screens/auth/login_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_routes.dart';
import '../../core/localization/s.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey        = GlobalKey<FormState>();
  final _emailCtrl      = TextEditingController();
  final _passwordCtrl   = TextEditingController();
  bool  _passwordVisible = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    await auth.signIn(_emailCtrl.text.trim(), _passwordCtrl.text);
    if (!mounted) return;
    if (auth.error == null) context.go(AppRoutes.dashboard);
  }

  Future<void> _loginWithGoogle() async {
    final auth = context.read<AuthProvider>();
    await auth.signInWithGoogle();
    if (!mounted) return;
    if (auth.error == null && auth.isLoggedIn) context.go(AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final cs     = Theme.of(context).colorScheme;
    final seed   = context.watch<ThemeProvider>().seedColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return CustomScrollView(
            slivers: [
              // ── Hero header ───────────────────────────────────────────────
              SliverToBoxAdapter(child: _buildHeader(cs, seed, isDark)),

              // ── Form card ─────────────────────────────────────────────────
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildFormCard(context, cs, auth),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(ColorScheme cs, Color seed, bool isDark) {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            seed,
            Color.lerp(seed, Colors.black, 0.25)!,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  'assets/images/app_icon.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Finance KH',
              style: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              S.current.appName,
              style: GoogleFonts.battambang(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Form card ─────────────────────────────────────────────────────────────

  Widget _buildFormCard(BuildContext context, ColorScheme cs, AuthProvider auth) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title
              Text(
                S.current.login,
                style: GoogleFonts.battambang(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                S.current.welcomeBack,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 14,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),

              // Error banner
              if (auth.error != null) ...[
                _errorBanner(cs, _friendlyError(auth.error!)),
                const SizedBox(height: 16),
              ],

              // Email field
              _field(
                controller: _emailCtrl,
                label: S.current.email,
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.isEmpty) return S.current.fieldRequired;
                  if (!v.contains('@')) return S.current.invalidEmail;
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Password field
              _field(
                controller: _passwordCtrl,
                label: S.current.password,
                icon: Icons.lock_outline,
                obscureText: !_passwordVisible,
                suffixIcon: IconButton(
                  icon: Icon(
                    _passwordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return S.current.fieldRequired;
                  if (v.length < 6) return S.current.passwordTooShort;
                  return null;
                },
              ),

              // Forgot password
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    S.current.forgotPassword,
                    style: GoogleFonts.battambang(
                      fontSize: 13,
                      color: cs.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),

              // Login button
              _loginButton(cs, auth),
              const SizedBox(height: 20),

              // Divider
              _divider(cs),
              const SizedBox(height: 20),

              // Google button
              _googleButton(cs, auth),
              const SizedBox(height: 28),

              // Register link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    S.current.noAccount,
                    style: GoogleFonts.battambang(
                      fontSize: 13,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.register),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      S.current.register,
                      style: GoogleFonts.battambang(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _friendlyError(String raw) {
    final c = raw.toLowerCase();
    if (c.contains('invalid-credential') ||
        c.contains('wrong-password') ||
        c.contains('user-not-found')) {
      return S.current.authInvalidCredential;
    }
    if (c.contains('invalid-email')) { return S.current.authInvalidEmail; }
    if (c.contains('user-disabled')) { return S.current.authUserDisabled; }
    if (c.contains('too-many-requests')) { return S.current.authTooManyRequests; }
    if (c.contains('network-request-failed')) { return S.current.authNetworkError; }
    return S.current.authGenericError;
  }

  Widget _errorBanner(ColorScheme cs, String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_outlined, color: cs.onErrorContainer, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.battambang(
                fontSize: 13,
                color: cs.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    final cs = Theme.of(context).colorScheme;
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: TextStyle(fontFamily: 'Roboto', color: cs.onSurface, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.battambang(fontSize: 14),
        prefixIcon: Icon(icon, size: 20, color: cs.onSurfaceVariant),
        suffixIcon: suffixIcon,
      ),
      validator: validator,
    );
  }

  Widget _loginButton(ColorScheme cs, AuthProvider auth) {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: auth.isLoading ? null : _login,
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        child: auth.isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: cs.onPrimary,
                ),
              )
            : Text(
                S.current.login,
                style: GoogleFonts.battambang(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: cs.onPrimary,
                ),
              ),
      ),
    );
  }

  Widget _divider(ColorScheme cs) {
    return Row(
      children: [
        Expanded(child: Divider(color: cs.outlineVariant)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            S.current.orDivider,
            style: GoogleFonts.battambang(
              fontSize: 13,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(child: Divider(color: cs.outlineVariant)),
      ],
    );
  }

  Widget _googleButton(ColorScheme cs, AuthProvider auth) {
    return SizedBox(
      height: 54,
      child: OutlinedButton(
        onPressed: auth.isLoading ? null : _loginWithGoogle,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: cs.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          backgroundColor: cs.surface,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google logo (coloured squares)
            _googleLogo(),
            const SizedBox(width: 12),
            Text(
              S.current.loginWithGoogle,
              style: GoogleFonts.battambang(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Simple Google "G" logo using coloured blocks.
  Widget _googleLogo() {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

// ── Google logo painter ───────────────────────────────────────────────────────

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = size.width / 2;

    // Background circle
    canvas.drawCircle(
      Offset(cx, cy), r,
      Paint()..color = Colors.white,
    );

    // Colour arcs (rough G shape)
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.82);
    const stroke = 3.5;

    void arc(double start, double sweep, Color color) {
      canvas.drawArc(
        rect, start, sweep, false,
        Paint()
          ..color  = color
          ..style  = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap   = StrokeCap.round,
      );
    }

    arc(0.4, 1.3,  const Color(0xFF4285F4)); // blue  (right)
    arc(1.7, 1.2,  const Color(0xFF34A853)); // green (bottom)
    arc(2.9, 1.1,  const Color(0xFFFBBC05)); // yellow(left)
    arc(4.0, 0.9,  const Color(0xFFEA4335)); // red   (top-right)

    // Horizontal bar of the G
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + r * 0.72, cy),
      Paint()
        ..color       = const Color(0xFF4285F4)
        ..strokeWidth = stroke
        ..strokeCap   = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GoogleLogoPainter old) => false;
}
