import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography built on Cairo (excellent Arabic support). The scale is tuned
/// for a tighter, more deliberate hierarchy — display/headline/title sizes
/// carry a small negative letter-spacing so large Arabic and Latin text reads
/// crisp rather than loose — and includes a dedicated tabular-figure style for
/// stat/metric numbers so digits align in a grid.
class AppTextStyles {
  AppTextStyles._();

  static TextTheme get textTheme => TextTheme(
        displayLarge: GoogleFonts.cairo(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            height: 1.2,
            letterSpacing: -0.5,
            color: AppColors.textPrimary),
        displaySmall: GoogleFonts.cairo(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            height: 1.2,
            letterSpacing: -0.4,
            color: AppColors.textPrimary),
        headlineMedium: GoogleFonts.cairo(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 1.25,
            letterSpacing: -0.3,
            color: AppColors.textPrimary),
        headlineSmall: GoogleFonts.cairo(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            height: 1.3,
            letterSpacing: -0.2,
            color: AppColors.textPrimary),
        titleLarge: GoogleFonts.cairo(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 1.3,
            letterSpacing: -0.2,
            color: AppColors.textPrimary),
        titleMedium: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.35,
            color: AppColors.textPrimary),
        titleSmall: GoogleFonts.cairo(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.35,
            color: AppColors.textPrimary),
        bodyLarge: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            height: 1.45,
            color: AppColors.textPrimary),
        bodyMedium: GoogleFonts.cairo(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            height: 1.45,
            color: AppColors.textSecondary),
        bodySmall: GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            height: 1.4,
            color: AppColors.textSecondary),
        labelLarge: GoogleFonts.cairo(
            fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
        labelMedium: GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary),
        labelSmall: GoogleFonts.cairo(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            color: AppColors.textTertiary),
      );

  /// Large metric number with tabular figures (used by stat cards).
  static TextStyle statNumber = GoogleFonts.cairo(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
