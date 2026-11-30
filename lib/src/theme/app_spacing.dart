import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Sistem Jarak & Spacing Resmi MyIDN
class AppSpacing {
  AppSpacing._();

  // Spacing values
  static double get xs => 4.r;
  static double get sm => 8.r;
  static double get md => 12.r;
  static double get lg => 16.r;
  static double get xl => 20.r;
  static double get xxl => 24.r;
  static double get xxxl => 32.r;

  // Standar target sentuh Android (minimal 48x48 logical pixels)
  static const double minTouchTarget = 48.0;

  // EdgeInsets umum
  static EdgeInsets get page => EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h);
  static EdgeInsets get pageHorizontal => EdgeInsets.symmetric(horizontal: 16.w);
  static EdgeInsets get card => EdgeInsets.all(14.r);
  static EdgeInsets get cardCompact => EdgeInsets.all(10.r);
  static EdgeInsets get input => EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h);
  static EdgeInsets get button => EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h);
}
