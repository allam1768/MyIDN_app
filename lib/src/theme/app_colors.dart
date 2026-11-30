import 'package:flutter/material.dart';

/// Sistem Warna Resmi MyIDN (100% Solid Flat)
/// Bebas gradien, 90% netral elegan, 1 aksen biru solid dengan kontras tinggi (WCAG AA).
class AppColors {
  AppColors._();

  // ==========================================
  // 1. Netral (90% Permukaan & Teks)
  // ==========================================
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFF1F5F9);
  static const Color surfaceTertiary = Color(0xFFE2E8F0);

  static const Color border = Color(0xFFE2E8F0);
  static const Color borderSubtle = Color(0xFFF1F5F9);
  static const Color divider = Color(0xFFE2E8F0);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textInverse = Color(0xFFFFFFFF);

  // ==========================================
  // 2. Aksen Tunggal (Solid Brand Accent)
  // ==========================================
  static const Color primary = Color(0xFF1D4ED8);
  static const Color primaryPressed = Color(0xFF1E40AF);
  static const Color primaryLight = Color(0xFFEFF6FF);
  static const Color primaryBorder = Color(0xFFBFDBFE);

  // ==========================================
  // 3. Status Semantik Nyata (Khusus Status Riil)
  // ==========================================
  // Sukses / Hadir / LMS Online
  static const Color success = Color(0xFF059669);
  static const Color successBg = Color(0xFFECFDF5);
  static const Color successBorder = Color(0xFFA7F3D0);

  // Peringatan / Izin / Tenggat Dekat
  static const Color warning = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFFFBEB);
  static const Color warningBorder = Color(0xFFFDE68A);

  // Bahaya / Sakit / Overdue / Error / Logout
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFEF2F2);
  static const Color dangerBorder = Color(0xFFFECACA);

  // ==========================================
  // 4. Menu Layanan Netral (Anti Pelangi)
  // ==========================================
  static const Color menuSurface = Color(0xFFF1F5F9);
  static const Color menuIcon = Color(0xFF0F172A);
  static const Color menuBorder = Color(0xFFE2E8F0);
}
