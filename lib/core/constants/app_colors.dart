import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand / Primary ──────────────────────────────────────────────────────
  static const Color primary = Color(0xFF1B5E20);       // Deep green (KHR feel)
  static const Color primaryLight = Color(0xFF43A047);
  static const Color primaryDark = Color(0xFF003300);

  static const Color secondary = Color(0xFFFF8F00);     // Amber accent
  static const Color secondaryLight = Color(0xFFFFCA28);
  static const Color secondaryDark = Color(0xFFE65100);

  // ── Semantic ─────────────────────────────────────────────────────────────
  static const Color income = Color(0xFF2E7D32);        // Green for income
  static const Color expense = Color(0xFFC62828);       // Red for expense
  static const Color debt = Color(0xFF6A1B9A);          // Purple for debt
  static const Color warning = Color(0xFFF9A825);
  static const Color info = Color(0xFF0277BD);

  // ── Light Theme ──────────────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF5F7FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightDivider = Color(0xFFE0E0E0);
  static const Color lightTextPrimary = Color(0xFF1A1A2E);
  static const Color lightTextSecondary = Color(0xFF757575);
  static const Color lightTextHint = Color(0xFFBDBDBD);
  static const Color lightIcon = Color(0xFF424242);

  // ── Dark Theme ───────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkCard = Color(0xFF21262D);
  static const Color darkDivider = Color(0xFF30363D);
  static const Color darkTextPrimary = Color(0xFFE6EDF3);
  static const Color darkTextSecondary = Color(0xFF8B949E);
  static const Color darkTextHint = Color(0xFF484F58);
  static const Color darkIcon = Color(0xFFC9D1D9);

  // ── Debt ─────────────────────────────────────────────────────────────────
  static const Color debtIOwe = Color(0xFFC62828);       // Red — I owe
  static const Color debtTheyOwe = Color(0xFF1565C0);    // Blue — they owe

  // ── Semantic Aliases ─────────────────────────────────────────────────────
  /// Use for secondary/hint text across the app
  static const Color textSecondary = lightTextSecondary;
  /// Use for dividers and borders
  static const Color divider = lightDivider;

  // ── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient balanceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );

  // ── Category Colors ──────────────────────────────────────────────────────
  static const List<Color> categoryColors = [
    Color(0xFF1B5E20), // Food
    Color(0xFF0D47A1), // Transport
    Color(0xFF4A148C), // Shopping
    Color(0xFF880E4F), // Health
    Color(0xFFE65100), // Entertainment
    Color(0xFF006064), // Utilities
    Color(0xFF37474F), // Education
    Color(0xFF4E342E), // Other
  ];
}
