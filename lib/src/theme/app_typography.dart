import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Sistem Tipografi Resmi MyIDN
/// - UI & Heading: Plus Jakarta Sans
/// - Body Text: DM Sans
/// - Angka / Jam / Countdown / NIM: Tabular Figures (FontFeature.tabularFigures())
class AppTypography {
  AppTypography._();

  // Tabular feature list
  static const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

  // Headings (Plus Jakarta Sans)
  static TextStyle headingLarge({Color color = AppColors.textPrimary}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 20.sp,
      fontWeight: FontWeight.w700,
      color: color,
      letterSpacing: -0.4,
      height: 1.25,
    );
  }

  static TextStyle headingMedium({Color color = AppColors.textPrimary}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 16.sp,
      fontWeight: FontWeight.w700,
      color: color,
      letterSpacing: -0.3,
      height: 1.3,
    );
  }

  static TextStyle headingSmall({Color color = AppColors.textPrimary}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 14.sp,
      fontWeight: FontWeight.w700,
      color: color,
      letterSpacing: -0.2,
      height: 1.35,
    );
  }

  // Body Texts (DM Sans)
  static TextStyle bodyLarge({Color color = AppColors.textPrimary}) {
    return GoogleFonts.dmSans(
      fontSize: 14.sp,
      fontWeight: FontWeight.w400,
      color: color,
      height: 1.45,
    );
  }

  static TextStyle bodyMedium({Color color = AppColors.textSecondary}) {
    return GoogleFonts.dmSans(
      fontSize: 13.sp,
      fontWeight: FontWeight.w400,
      color: color,
      height: 1.4,
    );
  }

  static TextStyle bodySmall({Color color = AppColors.textMuted}) {
    return GoogleFonts.dmSans(
      fontSize: 12.sp,
      fontWeight: FontWeight.w400,
      color: color,
      height: 1.35,
    );
  }

  // Labels & UI Action Text (Plus Jakarta Sans)
  static TextStyle labelLarge({Color color = AppColors.textPrimary}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 14.sp,
      fontWeight: FontWeight.w600,
      color: color,
      letterSpacing: -0.1,
    );
  }

  static TextStyle labelMedium({Color color = AppColors.textPrimary}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 12.sp,
      fontWeight: FontWeight.w600,
      color: color,
      letterSpacing: -0.1,
    );
  }

  static TextStyle labelSmall({Color color = AppColors.textSecondary}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 11.sp,
      fontWeight: FontWeight.w600,
      color: color,
      letterSpacing: -0.05,
    );
  }

  // Tabular Text (Jam, NIM, Countdown, Counter Angka)
  static TextStyle monoTime({
    Color color = AppColors.textPrimary,
    double? fontSize,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize ?? 13.sp,
      fontWeight: fontWeight,
      color: color,
      fontFeatures: tabularFigures,
      letterSpacing: -0.2,
    );
  }

  static TextStyle monoNim({
    Color color = AppColors.textSecondary,
    double? fontSize,
  }) {
    return GoogleFonts.dmSans(
      fontSize: fontSize ?? 12.sp,
      fontWeight: FontWeight.w500,
      color: color,
      fontFeatures: tabularFigures,
      letterSpacing: 0.3,
    );
  }
}
