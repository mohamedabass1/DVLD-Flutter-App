import 'package:flutter/material.dart';

/// Design tokens for spacing, radii, motion and elevation.
///
/// Centralizing these removes the magic numbers (14/16/20/24/28…) that were
/// scattered across screens and keeps the whole app on one 4-pt rhythm.
/// Because everything visual is derived from tokens, a dark theme can be
/// layered in later without touching individual screens.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Standard page padding for scrollable content.
  static const EdgeInsets screen = EdgeInsets.all(lg);
  static const EdgeInsets screenH = EdgeInsets.symmetric(horizontal: lg);

  /// Extra bottom padding used when a screen has a sticky action bar, so the
  /// last item never hides behind it.
  static const EdgeInsets screenWithActionBar =
      EdgeInsets.fromLTRB(lg, lg, lg, 96);
}

class AppRadius {
  AppRadius._();

  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius rSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius rMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius rLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius rXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius rPill = BorderRadius.all(Radius.circular(pill));
}

class AppDurations {
  AppDurations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 380);
}

/// Soft, layered shadows tinted with the brand indigo (#1A1F45) so elevation
/// reads as depth rather than a hard grey drop shadow.
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> e1 = [
    BoxShadow(color: Color(0x0F1A1F45), blurRadius: 3, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0A1A1F45), blurRadius: 2, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> e2 = [
    BoxShadow(color: Color(0x141A1F45), blurRadius: 14, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x0D1A1F45), blurRadius: 4, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> e3 = [
    BoxShadow(color: Color(0x211A1F45), blurRadius: 28, offset: Offset(0, 12)),
  ];
}
