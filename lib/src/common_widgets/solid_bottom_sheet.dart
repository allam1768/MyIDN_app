import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';

/// Modal BottomSheet Solid Flat MyIDN
class SolidBottomSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailingAction;
  final EdgeInsetsGeometry? padding;

  const SolidBottomSheet({
    super.key,
    required this.title,
    required this.child,
    this.trailingAction,
    this.padding,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget child,
    Widget? trailingAction,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SolidBottomSheet(
        title: title,
        trailingAction: trailingAction,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.sheetTop,
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1.w),
          left: BorderSide(color: AppColors.border, width: 1.w),
          right: BorderSide(color: AppColors.border, width: 1.w),
        ),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag Handle
            Center(
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 8.h),
                width: 36.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),

            // Header Bar
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 8.w, 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppTypography.headingMedium(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ?trailingAction,
                  SizedBox(
                    width: 48.w,
                    height: 48.h,
                    child: IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        size: 20.sp,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Tutup',
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1.h, thickness: 1.h, color: AppColors.border),

            // Sheet Body
            Flexible(
              child: SingleChildScrollView(
                padding: padding ?? EdgeInsets.all(16.r),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
