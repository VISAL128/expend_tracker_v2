// core/theme/app_text_styles.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  AppTextStyles._();

  /// Numbers, amounts, dates → Poppins
  static TextStyle number({
    double size = 16,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) =>
      GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

  /// Khmer labels, titles, buttons → Noto Sans Khmer
  static TextStyle khmer({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
  }) =>
      GoogleFonts.notoSansKhmer(
          fontSize: size, fontWeight: weight, color: color);

  /// Hero balance display (white, 36px)
  static TextStyle balanceLarge(Color color) => GoogleFonts.poppins(
      fontSize: 36, fontWeight: FontWeight.w700, color: color);

  /// Section header (Khmer, 16px, semi-bold)
  static TextStyle sectionHeader(BuildContext context) =>
      GoogleFonts.notoSansKhmer(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).textTheme.titleMedium?.color,
      );
}
