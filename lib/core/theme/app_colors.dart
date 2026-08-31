import 'package:flutter/material.dart';

/// App color tokens.
///
/// Brand identity is **royal indigo + amber**. On top of the base palette we
/// add tonal *container* colors (soft tints) used by badges, banners and icon
/// chips, plus gradients for hero surfaces and a deterministic monogram palette
/// for avatar fallbacks.
///
/// Everything visual in the app derives from these tokens, so the entire look
/// can be re-skinned by editing this one file — no per-screen changes needed.
class AppColors {
  AppColors._();

  // ── Brand ────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF2E3A8C); // royal indigo
  static const Color primaryLight = Color(0xFF4656B3);
  static const Color primaryDark = Color(0xFF212A66);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE4E7F7); // soft indigo tint
  static const Color secondary = Color(0xFFE8A317); // amber accent
  static const Color secondarySoft = Color(0xFFFBEECD); // soft amber tint
  static const Color secondaryDark = Color(0xFFA9700F); // amber on soft-amber
  static const Color onSecondary = Color(0xFF3A2A00); // ink on full amber

  // ── Surfaces & neutrals ────────────────────────────────────────────────────
  static const Color background = Color(0xFFF3F4FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF4F5FB); // inputs, subtle fills
  static const Color surfaceHigh = Color(0xFFE9EBF6); // chips, icon wells
  static const Color textPrimary = Color(0xFF171A2B);
  static const Color textSecondary = Color(0xFF5B6079);
  static const Color textTertiary = Color(0xFF7C819B);
  static const Color border = Color(0xFFE2E5F1);
  static const Color hairline = Color(0xFFECEEF8);

  /// Base ink used to tint elevation shadows (see [AppShadows]) and the
  /// snackbar surface, so depth reads as brand-indigo rather than flat grey.
  static const Color shadowInk = Color(0xFF1A1F45);
  static const Color inkSurface = Color(0xFF262E63); // dark indigo (snackbars)

  // ── Semantic (+ soft containers) ───────────────────────────────────────────
  static const Color success = Color(0xFF2F8558);
  static const Color successBg = Color(0xFFE5F1EA);
  static const Color warning = Color(0xFFB5790A);
  static const Color warningBg = Color(0xFFFBF0D9);
  static const Color error = Color(0xFFC0392B);
  static const Color errorBg = Color(0xFFFBE9E7);
  static const Color info = Color(0xFF127C93); // teal — distinct from indigo
  static const Color infoBg = Color(0xFFE0F0F3);

  // ── Gradients ──────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [primaryLight, primary],
  );
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF3B47A6), primaryDark],
  );

  // ── Monogram avatar palette ────────────────────────────────────────────────
  /// Gradient pairs used for initials-based avatars. Picked deterministically
  /// from a name so the same person always gets the same color. Tuned to the
  /// indigo/amber family (indigo, teal, amber, violet, rose, blue).
  static const List<List<Color>> monograms = [
    [Color(0xFF5865C4), Color(0xFF2E3A8C)],
    [Color(0xFF1E8A9A), Color(0xFF0F5F6B)],
    [Color(0xFFD69A2A), Color(0xFFA97016)],
    [Color(0xFF7A5CC0), Color(0xFF4A3170)],
    [Color(0xFFC65B7C), Color(0xFF8A3A55)],
    [Color(0xFF3E7BD0), Color(0xFF255296)],
  ];

  static List<Color> monogramFor(String seed) {
    if (seed.isEmpty) return monograms.first;
    final code = seed.codeUnits.fold<int>(0, (a, b) => a + b);
    return monograms[code % monograms.length];
  }
}
