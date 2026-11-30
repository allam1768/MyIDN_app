import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Item navigasi untuk FloatingCapsuleNavBar
class NavItemData {
  final IconData icon;
  final String label;

  const NavItemData({
    required this.icon,
    required this.label,
  });
}

/// Floating Capsule Bottom Navigation Bar (Pilihan B: White Solid Floating Capsule)
/// 100% Solid Flat (Tanpa Gradien), seragam menggunakan Material Rounded Icons.
class FloatingCapsuleNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<NavItemData> defaultItems = [
    NavItemData(
      icon: Icons.home_rounded,
      label: 'Beranda',
    ),
    NavItemData(
      icon: Icons.calendar_month_rounded,
      label: 'Jadwal',
    ),
    NavItemData(
      icon: Icons.assignment_rounded,
      label: 'Tugas',
    ),
    NavItemData(
      icon: Icons.person_rounded,
      label: 'Akun',
    ),
  ];

  const FloatingCapsuleNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36.r),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.5.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
      child: Row(
        children: List.generate(defaultItems.length, (index) {
          final isSelected = currentIndex == index;
          final item = defaultItems[index];

          return Expanded(
            flex: isSelected ? 3 : 2,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onTap(index);
                },
                borderRadius: BorderRadius.circular(24.r),
                child: Container(
                  height: 44.h,
                  alignment: Alignment.center,
                  decoration: isSelected
                      ? BoxDecoration(
                          color: const Color(0xFF1F81FF),
                          borderRadius: BorderRadius.circular(24.r),
                        )
                      : null,
                  child: isSelected
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item.icon,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                            SizedBox(width: 6.w),
                            Flexible(
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Icon(
                          item.icon,
                          color: const Color(0xFF64748B),
                          size: 22.sp,
                        ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
