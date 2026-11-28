import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_tones.dart';

/// The Rasa "Mela" theme — a single dark, festive look (the app commits to it,
/// like the prototype). Baloo 2 everywhere; marigold is the brand colour.
abstract final class AppTheme {
  static const double fontSizeFactor = 1.0;

  /// The display font family (Baloo 2) used by the shared kit for headings.
  static String? get displayFontFamily => GoogleFonts.baloo2().fontFamily;

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.accent,
      onPrimary: AppColors.accentInk,
      primaryContainer: AppColors.accentSoft,
      onPrimaryContainer: AppColors.fg,
      secondary: AppColors.pink,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.accentSoft,
      onSecondaryContainer: AppColors.fg,
      surface: AppColors.surface,
      onSurface: AppColors.fg,
      surfaceContainerHighest: AppColors.surface2,
      onSurfaceVariant: AppColors.muted,
      outline: AppColors.line,
      outlineVariant: AppColors.line,
      error: AppColors.danger,
      onError: Colors.white,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      canvasColor: AppColors.bg,
    );

    return base.copyWith(
      textTheme: GoogleFonts.baloo2TextTheme(base.textTheme).apply(
        bodyColor: AppColors.fg,
        displayColor: AppColors.fg,
        fontSizeFactor: fontSizeFactor,
      ),
      extensions: const [AppTones.dark],
      splashColor: AppColors.accentSoft,
      highlightColor: AppColors.accentSoft,
    );
  }

  /// Single committed look — light == dark so the toggle never changes it.
  static ThemeData get light => dark;
}

/// Convenience display text styles (Baloo, bold, tight) for Mela headings.
abstract final class MelaText {
  static TextStyle h1(BuildContext c) => GoogleFonts.baloo2(
    fontSize: 34,
    height: 1.05,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    color: AppColors.fg,
  );

  static TextStyle h2(BuildContext c) => GoogleFonts.baloo2(
    fontSize: 24,
    height: 1.1,
    fontWeight: FontWeight.w800,
    color: AppColors.fg,
  );

  static TextStyle h3(BuildContext c) => GoogleFonts.baloo2(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.fg,
  );

  static TextStyle muted(BuildContext c, {double size = 13}) =>
      GoogleFonts.baloo2(
        fontSize: size,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: AppColors.muted,
      );
}
