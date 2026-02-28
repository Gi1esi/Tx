import 'package:flutter/material.dart';

/// Transactly color palette — "Dark Wealth" theme
///
/// Primary surface:  Deep charcoal  #0F1117
/// Accent:           Electric green #00E676
/// Secondary accent: Warm amber     #FFB300
/// Danger/debit:     Coral red      #FF5252
abstract class AppColors {
  AppColors._();

  // ── Base surfaces ──────────────────────────────────────────────────────────
  static const background     = Color(0xFF0F1117); // main scaffold background
  static const surface        = Color(0xFF1A1D27); // cards, sheets
  static const surfaceHigh    = Color(0xFF22263A); // elevated cards, selected states
  static const surfaceBorder  = Color(0xFF2A2E42); // dividers, input borders

  // ── Brand accent ───────────────────────────────────────────────────────────
  static const primary        = Color(0xFF00E676); // electric emerald — CTAs, active states
  static const primaryDim     = Color(0xFF00C853); // slightly muted for secondary buttons
  static const primaryMuted   = Color(0x2600E676); // 15% opacity — for tinted backgrounds

  // ── Semantic colors ────────────────────────────────────────────────────────
  static const income         = Color(0xFF00E676); // credit / money in  — same as primary
  static const expense        = Color(0xFFFF5252); // debit  / money out — coral red
  static const expenseMuted   = Color(0x26FF5252); // 15% opacity red
  static const warning        = Color(0xFFFFB300); // budget alerts, amber
  static const warningMuted   = Color(0x26FFB300); // 15% opacity amber

  // ── Text ───────────────────────────────────────────────────────────────────
  static const textPrimary    = Color(0xFFF1F3FA); // primary text — off-white
  static const textSecondary  = Color(0xFF8B90A7); // secondary / labels
  static const textDisabled   = Color(0xFF4A4F66); // disabled / placeholder
  static const textInverse    = Color(0xFF0F1117); // text on bright accent backgrounds

  // ── Category chip palette ──────────────────────────────────────────────────
  // These are the 14 default category colors stored as hex strings in the DB.
  // Kept here as Color objects for easy use in UI.
  static const categoryRed     = Color(0xFFF44336);
  static const categoryOrange  = Color(0xFFFF9800);
  static const categoryPurple  = Color(0xFF9C27B0);
  static const categoryBlue    = Color(0xFF2196F3);
  static const categoryPink    = Color(0xFFE91E63);
  static const categoryIndigo  = Color(0xFF3F51B5);
  static const categoryCyan    = Color(0xFF00BCD4);
  static const categorySlate   = Color(0xFF607D8B);
  static const categoryBrown   = Color(0xFF795548);
  static const categoryGreen   = Color(0xFF4CAF50);
  static const categoryLime    = Color(0xFF8BC34A);
  static const categoryTeal    = Color(0xFF009688);
  static const categoryGrey    = Color(0xFF9E9E9E);
  static const categoryLight   = Color(0xFFBDBDBD);

  // ── Utility ────────────────────────────────────────────────────────────────
  static const transparent    = Colors.transparent;
  static const white          = Color(0xFFFFFFFF);
  static const black          = Color(0xFF000000);

  /// Converts a hex string (with or without #) to a Color
  static Color fromHex(String hex) {
    final cleaned = hex.replaceAll('#', '');
    final value = int.parse('FF$cleaned', radix: 16);
    return Color(value);
  }

  /// Returns a muted (15% opacity) version of any color
  static Color muted(Color color) => color.withValues(alpha: 0.15);
}