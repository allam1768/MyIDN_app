import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';

enum StatusVariant { success, warning, danger, neutral, primary }

/// Status Pill / Badge Semantik (100% Solid Flat, Zero Emoji)
class StatusPill extends StatelessWidget {
  final String label;
  final StatusVariant variant;
  final bool showDot;
  final IconData? icon;
  final EdgeInsetsGeometry? padding;

  const StatusPill({
    super.key,
    required this.label,
    this.variant = StatusVariant.neutral,
    this.showDot = false,
    this.icon,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color bgColor;
    Color borderColor;

    switch (variant) {
      case StatusVariant.success:
        textColor = AppColors.success;
        bgColor = AppColors.successBg;
        borderColor = AppColors.successBorder;
        break;
      case StatusVariant.warning:
        textColor = AppColors.warning;
        bgColor = AppColors.warningBg;
        borderColor = AppColors.warningBorder;
        break;
      case StatusVariant.danger:
        textColor = AppColors.danger;
        bgColor = AppColors.dangerBg;
        borderColor = AppColors.dangerBorder;
        break;
      case StatusVariant.primary:
        textColor = AppColors.primary;
        bgColor = AppColors.primaryLight;
        borderColor = AppColors.primaryBorder;
        break;
      case StatusVariant.neutral:
        textColor = AppColors.textSecondary;
        bgColor = AppColors.surfaceSecondary;
        borderColor = AppColors.border;
        break;
    }

    return Container(
      padding: padding ?? EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.borderPill,
        border: Border.all(color: borderColor, width: 1.w),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showDot) ...[
            Container(
              width: 6.r,
              height: 6.r,
              decoration: BoxDecoration(
                color: textColor,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 5.w),
          ] else if (icon != null) ...[
            Icon(icon, size: 12.sp, color: textColor),
            SizedBox(width: 4.w),
          ],
          Text(
            label,
            style: AppTypography.labelSmall(color: textColor).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
