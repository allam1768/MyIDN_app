import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';

enum ButtonVariant { primary, secondary, ghost, danger }

/// Komponen Tombol Standar MyIDN (Zero Gradient, Target Sentuh >= 48x48)
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final double? height;
  final EdgeInsetsGeometry? padding;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.height,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    BorderSide borderSide = BorderSide.none;

    switch (variant) {
      case ButtonVariant.primary:
        bgColor = AppColors.primary;
        textColor = AppColors.textInverse;
        break;
      case ButtonVariant.secondary:
        bgColor = AppColors.surfaceSecondary;
        textColor = AppColors.textPrimary;
        borderSide = BorderSide(color: AppColors.border, width: 1.w);
        break;
      case ButtonVariant.ghost:
        bgColor = Colors.transparent;
        textColor = AppColors.primary;
        borderSide = BorderSide(color: AppColors.border, width: 1.w);
        break;
      case ButtonVariant.danger:
        bgColor = AppColors.danger;
        textColor = AppColors.textInverse;
        break;
    }

    final bool isEnabled = onPressed != null && !isLoading;
    if (!isEnabled && !isLoading) {
      bgColor = AppColors.surfaceSecondary;
      textColor = AppColors.textMuted;
      borderSide = BorderSide.none;
    }

    final buttonHeight = height ?? 48.h;

    Widget content;
    if (isLoading) {
      content = SizedBox(
        width: 20.r,
        height: 20.r,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(
            variant == ButtonVariant.secondary || variant == ButtonVariant.ghost
                ? AppColors.primary
                : Colors.white,
          ),
        ),
      );
    } else {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18.sp, color: textColor),
            SizedBox(width: 8.w),
          ],
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelLarge(color: textColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    final buttonWidget = Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderMd,
        side: borderSide,
      ),
      child: InkWell(
        onTap: isEnabled
            ? () {
                HapticFeedback.lightImpact();
                onPressed!();
              }
            : null,
        borderRadius: AppRadius.borderMd,
        child: Container(
          height: buttonHeight,
          padding: padding ?? EdgeInsets.symmetric(horizontal: 16.w),
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );

    if (isFullWidth) {
      return SizedBox(
        width: double.infinity,
        child: buttonWidget,
      );
    }

    return buttonWidget;
  }
}
