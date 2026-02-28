import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Transactly typography scale
///
/// Display/hero numbers → Playfair Display (financial gravitas)
/// Everything else      → DM Sans (clean, modern, readable)
///
/// To use Google Fonts add to pubspec.yaml:
///   google_fonts: ^6.2.1
/// Then replace FontFamily constants below with:
///   GoogleFonts.dmSans(...) and GoogleFonts.playfairDisplay(...)
abstract class AppTextStyles {
  AppTextStyles._();

  // ── Font families ──────────────────────────────────────────────────────────
  static const _body    = 'DM Sans';
  static const _display = 'Playfair Display';

  // ── Display — large financial numbers ─────────────────────────────────────

  /// Hero amount on dashboard e.g. "MWK 1,009,812"
  static const amountHero = TextStyle(
    fontFamily: _display,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -1.0,
    height: 1.1,
  );

  /// Medium amount e.g. in transaction cards
  static const amountMedium = TextStyle(
    fontFamily: _display,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );

  /// Small amount e.g. in list items
  static const amountSmall = TextStyle(
    fontFamily: _display,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
    height: 1.2,
  );

  // ── Headings ───────────────────────────────────────────────────────────────

  static const headingLarge = TextStyle(
    fontFamily: _body,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const headingMedium = TextStyle(
    fontFamily: _body,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static const headingSmall = TextStyle(
    fontFamily: _body,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
    height: 1.3,
  );

  // ── Body ───────────────────────────────────────────────────────────────────

  static const bodyLarge = TextStyle(
    fontFamily: _body,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const bodyMedium = TextStyle(
    fontFamily: _body,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const bodySmall = TextStyle(
    fontFamily: _body,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  // ── Labels ─────────────────────────────────────────────────────────────────

  static const labelLarge = TextStyle(
    fontFamily: _body,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
    height: 1.4,
  );

  static const labelMedium = TextStyle(
    fontFamily: _body,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
    letterSpacing: 0.5,
    height: 1.4,
  );

  /// Uppercase section headers e.g. "RECENT TRANSACTIONS"
  static const labelCaps = TextStyle(
    fontFamily: _body,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
    letterSpacing: 1.2,
    height: 1.4,
  );

  // ── Button text ────────────────────────────────────────────────────────────

  static const buttonPrimary = TextStyle(
    fontFamily: _body,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.textInverse,
    letterSpacing: 0.2,
  );

  static const buttonSecondary = TextStyle(
    fontFamily: _body,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
    letterSpacing: 0.2,
  );

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Quick color override — keeps all other style properties
  static TextStyle colored(TextStyle style, Color color) =>
      style.copyWith(color: color);
}