import 'package:flutter/material.dart';

/// Rasa "Mela" palette — festive velvet-wine night, marigold + pink glow.
/// Dark by design (the prototype's exact tokens). Values live only here;
/// widgets read them through the `ColorScheme` (`AppTheme`) or `AppTones`.
abstract final class AppColors {
  // ----- surfaces -----
  static const Color bg = Color(0xFF24082F);
  static const Color surface = Color(0xFF34113F);
  static const Color surface2 = Color(0xFF401650);
  static const Color line = Color(0xFF552066);

  // ----- text -----
  static const Color fg = Color(0xFFFFF4E6);
  static const Color muted = Color(0xFFCBA8D2);

  // ----- brand accents -----
  static const Color accent = Color(0xFFFFB627); // marigold
  static const Color accentInk = Color(0xFF24082F); // ink on marigold
  static const Color accentSoft = Color(0xFF4B2340);
  static const Color pink = Color(0xFFFF2E93);
  static const Color pinkDeep = Color(0xFF8A0E4F);
  static const Color goldDeep = Color(0xFFB87900);

  // ----- tones -----
  static const Color leaf = Color(0xFF4BE3A6);
  static const Color leafSoft = Color(0xFF1C3B3C);
  static const Color gold = Color(0xFFFFB627);
  static const Color goldSoft = Color(0xFF4A2F2A);
  static const Color danger = Color(0xFFFF5470);
  static const Color ok = Color(0xFF4BE3A6);

  static const Color star = Color(0xFFFFB627);

  // Gradient used on primary buttons / highlights.
  static const List<Color> grad = [Color(0xFFFFB627), Color(0xFFFFCB57)];
}
