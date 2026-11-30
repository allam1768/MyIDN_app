import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Skala Radius Terukur MyIDN (Bebas Bentuk Ekstrem / Anti AI Slop)
class AppRadius {
  AppRadius._();

  static double get xs => 4.r;
  static double get sm => 6.r;
  static double get md => 8.r; // Default input, button, tag
  static double get lg => 12.r; // Default card, dialog
  static double get xl => 16.r; // Default bottom sheet
  static double get pill => 999.r; // Badges, dots

  static BorderRadius get borderXs => BorderRadius.circular(xs);
  static BorderRadius get borderSm => BorderRadius.circular(sm);
  static BorderRadius get borderMd => BorderRadius.circular(md);
  static BorderRadius get borderLg => BorderRadius.circular(lg);
  static BorderRadius get borderXl => BorderRadius.circular(xl);
  static BorderRadius get borderPill => BorderRadius.circular(pill);

  // BottomSheet Radius
  static BorderRadius get sheetTop => BorderRadius.vertical(top: Radius.circular(xl));
}
