import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppColors {
  AppColors._();

  static final RxBool _isDark = true.obs;

  static void setTheme({required bool dark}) {
    _isDark.value = dark;
  }

  static bool get isDark => _isDark.value;

  // ─── Backgrounds ────────────────────────────────────────────────────────
  static Color get scaffoldBg => isDark
      ? const Color.fromARGB(255, 217, 220, 213)
      : const Color(0xFFF2F2FF);
  static Color get surfaceBg =>
      isDark ? const Color(0xFF1A1A2E) : const Color(0xFFFFFFFF);
  static Color get cardBg =>
      isDark ? const Color(0xFF1E1E30) : const Color(0xFFF8F8FF);
  static Color get inputBg =>
      isDark ? const Color(0xFF0F0F1A) : const Color(0xFFEEEEFF);

  // ─── Borders ────────────────────────────────────────────────────────────
  static Color get border =>
      isDark ? const Color.fromARGB(255, 210, 21, 21) : const Color(0xFFDDDDF0);
  static Color get borderSubtle => isDark
      ? const Color.fromARGB(255, 249, 169, 9)
      : const Color.fromARGB(255, 22, 22, 212);

  // ─── Text ───────────────────────────────────────────────────────────────
  static Color get textPrimary => isDark
      ? const Color.fromARGB(255, 2, 6, 230)
      : const Color.fromARGB(255, 3, 28, 107);
  static Color get textSecondary =>
      isDark ? const Color.fromARGB(255, 27, 5, 116) : const Color(0xFF6B6B8A);
  static Color get textMuted =>
      isDark ? const Color.fromARGB(255, 10, 3, 107) : const Color(0xFF9898B8);

  // ─── Accent (unchanged for both themes) ─────────────────────────────────
  static const Color primary = Color.fromARGB(255, 193, 193, 198);
  static const Color secondary = Color(0xFF48C6EF);
  static const Color high = Color(0xFFFF6B6B);
  static const Color medium = Color(0xFFFFBE0B);
  static const Color low = Color.fromARGB(255, 35, 177, 168);
}
