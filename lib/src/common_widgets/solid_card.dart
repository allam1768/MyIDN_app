import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// Kartu Solid Flat MyIDN (Zero Gradient, Zero Heavy Shadow, Zero Blur)
class SolidCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;
  final BorderRadius? borderRadius;

  const SolidCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.backgroundColor = AppColors.surface,
    this.borderColor = AppColors.border,
    this.borderWidth = 1.0,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius ?? AppRadius.borderLg;

    final cardContent = Container(
      padding: padding ?? EdgeInsets.all(14.r),
      child: child,
    );

    final cardDecoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: effectiveRadius,
      border: Border.all(
        color: borderColor,
        width: borderWidth.w,
      ),
    );

    if (onTap != null) {
      return Container(
        margin: margin,
        decoration: cardDecoration,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              onTap!();
            },
            borderRadius: effectiveRadius,
            child: cardContent,
          ),
        ),
      );
    }

    return Container(
      margin: margin,
      decoration: cardDecoration,
      child: cardContent,
    );
  }
}
