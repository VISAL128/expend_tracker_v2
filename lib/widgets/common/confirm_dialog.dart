// widgets/common/confirm_dialog.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

Future<bool> showConfirmDialog(
  BuildContext context,
  String message, {
  String? title,
  String? confirmLabel,
  bool isDestructive = false,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            title ?? AppStrings.confirmDelete,
            style: GoogleFonts.notoSansKhmer(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            message,
            style: GoogleFonts.notoSansKhmer(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                AppStrings.no,
                style: GoogleFonts.notoSansKhmer(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isDestructive ? AppColors.expense : AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                confirmLabel ?? AppStrings.yes,
                style: GoogleFonts.notoSansKhmer(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ) ??
      false;
}
