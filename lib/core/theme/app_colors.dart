import 'package:flutter/material.dart';

/// Rasa "Mela" palette — festive purple, marigold and pink. Values live only
/// here; widgets read them through the `ColorScheme` (`AppTheme`) or `AppTones`.
abstract final class AppColors {
  /// Brand colour — festive Mela purple. Seeds the Material 3 colour scheme.
  static const Color primary = Color(0xFF7C2FB4);

  // Tones that say *why* something happened (see `AppTones`).
  static const Color success = Color(0xFF16A34A);
  static const Color successOnDark = Color(0xFF4ADE80);

  /// Calm note — Mela pink.
  static const Color sky = Color(0xFFEC4899);

  /// Warm attention — marigold.
  static const Color apricot = Color(0xFFF59E0B);
  static const Color apricotOnDark = Color(0xFFFBBF24);

  /// Rating stars.
  static const Color star = Color(0xFFF5C518);
}
