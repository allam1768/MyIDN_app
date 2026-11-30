import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';

/// State Feedback Widget (Empty State & Error State Bersih & Faktual)
class StateFeedbackWidget extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isError;
  final bool isCompact;

  const StateFeedbackWidget({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    this.actionLabel,
    this.onAction,
    this.isError = false,
    this.isCompact = false,
  });

  /// Factory untuk Empty State standar
  factory StateFeedbackWidget.empty({
    required String title,
    required String message,
    IconData icon = Icons.inbox_rounded,
    String? actionLabel,
    VoidCallback? onAction,
    bool isCompact = false,
  }) {
    return StateFeedbackWidget(
      title: title,
      message: message,
      icon: icon,
      actionLabel: actionLabel,
      onAction: onAction,
      isError: false,
      isCompact: isCompact,
    );
  }

  /// Factory untuk Error State standar
  factory StateFeedbackWidget.error({
    String title = 'Gagal Memuat Data',
    required String message,
    IconData icon = Icons.error_outline_rounded,
    String actionLabel = 'Coba Lagi',
    VoidCallback? onRetry,
    bool isCompact = false,
  }) {
    return StateFeedbackWidget(
      title: title,
      message: message,
      icon: icon,
      actionLabel: actionLabel,
      onAction: onRetry,
      isError: true,
      isCompact: isCompact,
    );
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = isError ? AppColors.danger : AppColors.textSecondary;
    final iconBgColor = isError ? AppColors.dangerBg : AppColors.surfaceSecondary;
    final iconBorderColor = isError ? AppColors.dangerBorder : AppColors.border;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 16.w : 24.w,
          vertical: isCompact ? 16.h : 32.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: isCompact ? 40.r : 52.r,
              height: isCompact ? 40.r : 52.r,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: AppRadius.borderLg,
                border: Border.all(color: iconBorderColor, width: 1.w),
              ),
              child: Icon(
                icon,
                size: isCompact ? 22.sp : 28.sp,
                color: iconColor,
              ),
            ),
            SizedBox(height: isCompact ? 10.h : 14.h),
            Text(
              title,
              style: isCompact
                  ? AppTypography.headingSmall()
                  : AppTypography.headingMedium(),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            Text(
              message,
              style: AppTypography.bodyMedium(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: 16.h),
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: isError ? ButtonVariant.secondary : ButtonVariant.primary,
                isFullWidth: false,
                icon: isError ? Icons.refresh_rounded : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
