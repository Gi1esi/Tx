import 'package:flutter/material.dart';

/// Consistent spacing scale based on a 4px grid.
/// Always use these — never hardcode padding/margin values.
abstract class AppSpacing {
  AppSpacing._();

  static const double xs  = 4;
  static const double sm  = 8;
  static const double md  = 12;
  static const double lg  = 16;
  static const double xl  = 20;
  static const double x2l = 24;
  static const double x3l = 32;
  static const double x4l = 40;
  static const double x5l = 48;
  static const double x6l = 64;

  // ── Common EdgeInsets shortcuts ────────────────────────────────────────────

  static const EdgeInsets pagePadding =
      EdgeInsets.symmetric(horizontal: lg, vertical: lg);

  static const EdgeInsets cardPadding =
      EdgeInsets.symmetric(horizontal: lg, vertical: md);

  static const EdgeInsets listItemPadding =
      EdgeInsets.symmetric(horizontal: lg, vertical: md);

  static const EdgeInsets chipPadding =
      EdgeInsets.symmetric(horizontal: md, vertical: xs + 2);

  static const EdgeInsets sheetPadding =
      EdgeInsets.fromLTRB(lg, x2l, lg, x3l);

  // ── SizedBox shortcuts ─────────────────────────────────────────────────────

  static const Widget gapXs  = SizedBox(height: xs);
  static const Widget gapSm  = SizedBox(height: sm);
  static const Widget gapMd  = SizedBox(height: md);
  static const Widget gapLg  = SizedBox(height: lg);
  static const Widget gapXl  = SizedBox(height: xl);
  static const Widget gapX2l = SizedBox(height: x2l);
  static const Widget gapX3l = SizedBox(height: x3l);

  static const Widget hGapXs  = SizedBox(width: xs);
  static const Widget hGapSm  = SizedBox(width: sm);
  static const Widget hGapMd  = SizedBox(width: md);
  static const Widget hGapLg  = SizedBox(width: lg);
  static const Widget hGapXl  = SizedBox(width: xl);
}

/// Border radius constants
abstract class AppRadius {
  AppRadius._();

  static const double xs  = 4;
  static const double sm  = 8;
  static const double md  = 12;
  static const double lg  = 16;
  static const double xl  = 20;
  static const double x2l = 24;
  static const double full = 999; // pill shape

  static const BorderRadius cardRadius =
      BorderRadius.all(Radius.circular(lg));

  static const BorderRadius chipRadius =
      BorderRadius.all(Radius.circular(full));

  static const BorderRadius sheetRadius = BorderRadius.only(
    topLeft: Radius.circular(x2l),
    topRight: Radius.circular(x2l),
  );

  static const BorderRadius inputRadius =
      BorderRadius.all(Radius.circular(md));

  static const BorderRadius buttonRadius =
      BorderRadius.all(Radius.circular(md));
}