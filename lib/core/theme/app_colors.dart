import 'package:flutter/material.dart';

/// Rasa's palette: "After dark" (dark) and "Skin" (light). Values live only
/// here; widgets read them through the `ColorScheme` (`AppTheme`) or
/// `AppTones`.
abstract final class AppColors {
  // ----- After dark (dark) -----
  static const Color darkBackground = Color(0xFF12040A);
  static const Color darkSecondary = Color(0xFF210A14);
  static const Color darkElevated = Color(0xFF2E101D);
  static const Color darkHighest = Color(0xFF421A2B);
  static const Color darkText = Color(0xFFFFF3EC);
  static const Color darkMuted = Color(0xFFD0A9B3);
  static const Color darkOutline = Color(0xFF9A6C7C);
  static const Color darkHairline = Color(0xFF3D1827);
  static const Color darkAccent = Color(0xFFE6123D);
  static const Color darkAccentText = Color(0xFFFF6B8B);
  static const Color darkAccentSoft = Color(0xFF4A0B20);
  static const Color darkSage = Color(0xFFFFE0C2);
  static const Color darkSageSoft = Color(0xFF43241F);
  static const Color darkSuccess = Color(0xFF7FD6A4);
  static const Color darkWarning = Color(0xFFFFC061);
  static const Color darkDanger = Color(0xFFFF8A66);
  static const Color darkDangerSoft = Color(0xFF46190F);

  // ----- Skin (light) -----
  static const Color lightBackground = Color(0xFFFFEEEC);
  static const Color lightSecondary = Color(0xFFFFDCDE);
  static const Color lightElevated = Color(0xFFFFFFFF);
  static const Color lightHighest = Color(0xFFFFC4CC);
  static const Color lightText = Color(0xFF2A0713);
  static const Color lightMuted = Color(0xFF78404F);
  static const Color lightOutline = Color(0xFFA66F7E);
  static const Color lightHairline = Color(0xFFFAD0D4);
  static const Color lightAccent = Color(0xFFD90F3C);
  static const Color lightAccentText = Color(0xFFB80A33);
  static const Color lightAccentSoft = Color(0xFFFFD9DF);
  static const Color lightSage = Color(0xFF86184C);
  static const Color lightSageSoft = Color(0xFFFADAE6);
  static const Color lightSuccess = Color(0xFF1F6B45);
  static const Color lightWarning = Color(0xFF8A4B00);
  static const Color lightDanger = Color(0xFFA83200);
  static const Color lightDangerSoft = Color(0xFFFFE2D6);

  /// Titles in the loud voice: wine on skin.
  static const Color lightDisplay = Color(0xFF7A0630);

  /// The warmth at the top of a page, and the navigation bar.
  static const Color darkAura = Color(0xFF5A0726);
  static const Color lightAura = Color(0xFFFFA9BB);
  static const Color darkBar = Color(0xFF2E0B1B);
  static const Color lightBar = Color(0xFF3B0418);

  // ----- both -----

  /// Text and icons on the red accent.
  static const Color onAccent = Color(0xFFFFFFFF);

  /// Text and icons on a photo, and the shade that keeps them readable.
  static const Color onPhoto = Color(0xFFFFFFFF);
  static const Color photoShade = Color(0xFF12040A);

  /// The colours of Rasa's own drawings (`HeatArt`, `RasaMark`), the launcher
  /// icon and the main button. The same in both themes.
  static const Color night = Color(0xFF12040A);
  static const Color red = Color(0xFFE6123D);
  static const Color pink = Color(0xFFFF3D8B);
  static const Color wine = Color(0xFF6B062A);
  static const Color champagne = Color(0xFFFFE0C2);

  /// Where the main button's red ends; dark enough for white text.
  static const Color magenta = Color(0xFFC4107A);

  static const Color shadow = Color(0xFF5A0A22);
}
