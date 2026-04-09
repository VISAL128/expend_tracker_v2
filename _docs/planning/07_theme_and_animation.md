# 07 — Theme & Animation

## 🎨 Design Direction

**Aesthetic:** Clean, modern, warm — inspired by Cambodian colors (deep red, gold, cream)
**Font:** Noto Sans Khmer (Khmer text) + Poppins (numbers & English)
**Mode:** Supports Light & Dark

---

## 🎨 Color System

```dart
// core/constants/app_colors.dart

class AppColors {
  // ── Brand ─────────────────────────────────────
  static const primary        = Color(0xFFB5202E); // Khmer red
  static const primaryLight   = Color(0xFFE53935);
  static const primaryDark    = Color(0xFF7B0012);

  static const accent         = Color(0xFFD4A017); // Gold
  static const accentLight    = Color(0xFFFFD54F);

  // ── Semantic ──────────────────────────────────
  static const income         = Color(0xFF2E7D32); // Green
  static const expense        = Color(0xFFC62828); // Red
  static const debtIOwe       = Color(0xFFE64A19); // Orange-red
  static const debtTheyOwe    = Color(0xFF1565C0); // Blue

  // ── Neutral Light ─────────────────────────────
  static const background     = Color(0xFFF8F4EF); // Warm cream
  static const surface        = Color(0xFFFFFFFF);
  static const cardLight      = Color(0xFFFFF8F0);
  static const textPrimary    = Color(0xFF1A1A1A);
  static const textSecondary  = Color(0xFF757575);
  static const divider        = Color(0xFFE0D6CC);

  // ── Neutral Dark ──────────────────────────────
  static const backgroundDark = Color(0xFF121212);
  static const surfaceDark    = Color(0xFF1E1E1E);
  static const cardDark       = Color(0xFF2C2C2C);
  static const textPrimaryDark= Color(0xFFF5F5F5);

  // ── Gradient ──────────────────────────────────
  static const balanceGradient = LinearGradient(
    colors: [Color(0xFFB5202E), Color(0xFF7B0012)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const incomeGradient = LinearGradient(
    colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
```

---

## 🔤 Typography

```dart
// core/theme/app_text_styles.dart

import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  // Numbers & English → Poppins
  static TextStyle number({double size = 16, FontWeight weight = FontWeight.w600, Color? color}) =>
    GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

  // Khmer text → Noto Sans Khmer
  static TextStyle khmer({double size = 14, FontWeight weight = FontWeight.w400, Color? color}) =>
    GoogleFonts.notoSansKhmer(fontSize: size, fontWeight: weight, color: color);

  // Balance / Large amount
  static TextStyle balanceLarge(Color color) =>
    GoogleFonts.poppins(fontSize: 36, fontWeight: FontWeight.w700, color: color);

  // Section header
  static TextStyle sectionHeader(BuildContext context) =>
    GoogleFonts.notoSansKhmer(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).textTheme.titleMedium?.color,
    );
}
```

---

## 🌓 ThemeData Setup

```dart
// core/theme/app_theme.dart

class AppTheme {
  static ThemeData light() => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.surface,
      background: AppColors.background,
    ),
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: GoogleFonts.notoSansKhmer().fontFamily,

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.notoSansKhmer(
        fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 14),
        textStyle: GoogleFonts.notoSansKhmer(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      labelStyle: GoogleFonts.notoSansKhmer(color: AppColors.textSecondary),
    ),

    cardTheme: CardTheme(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),

    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: GoogleFonts.notoSansKhmer(fontSize: 11),
      unselectedLabelStyle: GoogleFonts.notoSansKhmer(fontSize: 11),
    ),
  );

  static ThemeData dark() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.primaryLight,
      secondary: AppColors.accentLight,
      surface: AppColors.surfaceDark,
    ),
    scaffoldBackgroundColor: AppColors.backgroundDark,
    fontFamily: GoogleFonts.notoSansKhmer().fontFamily,
    // Mirror light theme structure with dark colors
  );
}
```

---

## 🎬 Animation System

### 1. List Item Animation — Staggered Fade + Slide

Used in: Transaction History, Debt List, Bill List, Category List

```dart
// Using flutter_animate package

// Each list item animates in with staggered delay
child
  .animate(delay: Duration(milliseconds: index * 60))
  .fadeIn(duration: const Duration(milliseconds: 400))
  .slideY(
    begin: 0.15,
    end: 0,
    duration: const Duration(milliseconds: 400),
    curve: Curves.easeOut,
  );
```

---

### 2. Screen Transitions — GoRouter Custom Pages

```dart
// In GoRouter route definition

GoRoute(
  path: '/transaction/add',
  pageBuilder: (context, state) => CustomTransitionPage(
    child: const AddTransactionScreen(),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Slide up from bottom (modal style)
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
        child: child,
      );
    },
  ),
),

GoRoute(
  path: '/debt',
  pageBuilder: (context, state) => CustomTransitionPage(
    child: const DebtScreen(),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Fade + slide from right
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.05, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
          child: child,
        ),
      );
    },
  ),
),
```

---

### 3. Dashboard Load Animation

Cards and summary tiles animate in on first load:

```dart
// Dashboard screen init

Column(
  children: [
    BalanceCard().animate()
      .fadeIn(duration: 500.ms)
      .slideY(begin: -0.1, end: 0, curve: Curves.easeOut),

    const SizedBox(height: 16),

    IncomeSummaryRow().animate(delay: 200.ms)
      .fadeIn(duration: 400.ms)
      .slideY(begin: 0.1, end: 0),

    const SizedBox(height: 16),

    // Recent transactions with staggered delay
    StaggeredList(
      itemCount: transactions.length,
      itemBuilder: (_, i) => TransactionTile(transactions[i]),
    ),
  ],
)
```

---

### 4. FAB Animation (Add Button)

```dart
// Pulse + scale on tap
FloatingActionButton(
  onPressed: () => context.push('/transaction/add'),
  child: const Icon(Icons.add, size: 28),
).animate(onPlay: (c) => c.repeat(reverse: true))
 .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 800.ms);
```

---

### 5. Budget Progress Bar Animation

```dart
// Animated progress bar on budget card
TweenAnimationBuilder<double>(
  tween: Tween(begin: 0, end: usagePercent),
  duration: const Duration(milliseconds: 800),
  curve: Curves.easeOut,
  builder: (_, value, __) => LinearProgressIndicator(
    value: value,
    backgroundColor: AppColors.divider,
    valueColor: AlwaysStoppedAnimation(
      value > 0.9 ? AppColors.expense : AppColors.primary,
    ),
  ),
)
```

---

### 6. Balance Card Number Count-Up

```dart
// Count-up effect for balance display
TweenAnimationBuilder<double>(
  tween: Tween(begin: 0, end: balance),
  duration: const Duration(milliseconds: 1000),
  curve: Curves.easeOut,
  builder: (_, value, __) => Text(
    CurrencyFormatter.formatUSD(value),
    style: AppTextStyles.balanceLarge(Colors.white),
  ),
)
```

---

## 📐 Spacing System

```dart
class AppSpacing {
  static const xs  = 4.0;
  static const sm  = 8.0;
  static const md  = 16.0;
  static const lg  = 24.0;
  static const xl  = 32.0;
  static const xxl = 48.0;
}
```

---

## 🔘 Border Radius System

```dart
class AppRadius {
  static const sm  = BorderRadius.all(Radius.circular(8));
  static const md  = BorderRadius.all(Radius.circular(12));
  static const lg  = BorderRadius.all(Radius.circular(16));
  static const xl  = BorderRadius.all(Radius.circular(24));
  static const full= BorderRadius.all(Radius.circular(100));
}
```
