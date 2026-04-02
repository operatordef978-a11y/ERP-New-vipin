import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTypography {
  // Headings — Google Fonts Poppins
  static final pageTitle = GoogleFonts.poppins(
    fontSize: 22,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.textPrimary,
  );

  static final sectionHeader = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
  );

  static final cardTitle = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.textPrimary,
  );

  static final buttonText = GoogleFonts.poppins(
    fontSize: 15,
    fontWeight: FontWeight.w600, // SemiBold
    color: Colors.white,
  );

  // Body — Google Fonts Inter
  static final bodyText = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textPrimary,
  );

  static final subText = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textSecondary,
  );

  static final caption = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w300, // Light
    color: AppColors.textSecondary,
  );

  static final label =
      GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500, // Medium
        color: AppColors.textSecondary,
        letterSpacing: 1.5,
      ).copyWith(
        decoration: TextDecoration.none,
      ); // Uppercase typically handled in UI
}
