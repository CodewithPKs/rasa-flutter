import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Colours that say *why* something happened, beyond what the [ColorScheme]
/// offers. Read them with `AppTones.of(context)`. Registered on the theme by
/// `AppTheme`, so widgets need no brightness checks.
@immutable
class AppTones extends ThemeExtension<AppTones> {
  const AppTones({
    required this.success,
    required this.info,
    required this.warning,
    this.rating = AppColors.star,
    this.pink = AppColors.pink,
    this.pinkDeep = AppColors.pinkDeep,
    this.goldDeep = AppColors.goldDeep,
    this.muted = AppColors.muted,
    this.line = AppColors.line,
    this.surface2 = AppColors.surface2,
  });

  static const AppTones dark = AppTones(
    success: AppColors.leaf,
    info: AppColors.pink,
    warning: AppColors.gold,
  );

  final Color success;
  final Color info;
  final Color warning;
  final Color rating;
  final Color pink;
  final Color pinkDeep;
  final Color goldDeep;
  final Color muted;
  final Color line;
  final Color surface2;

  static AppTones of(BuildContext context) =>
      Theme.of(context).extension<AppTones>() ?? dark;

  @override
  AppTones copyWith({
    Color? success,
    Color? info,
    Color? warning,
    Color? rating,
    Color? pink,
    Color? pinkDeep,
    Color? goldDeep,
    Color? muted,
    Color? line,
    Color? surface2,
  }) => AppTones(
    success: success ?? this.success,
    info: info ?? this.info,
    warning: warning ?? this.warning,
    rating: rating ?? this.rating,
    pink: pink ?? this.pink,
    pinkDeep: pinkDeep ?? this.pinkDeep,
    goldDeep: goldDeep ?? this.goldDeep,
    muted: muted ?? this.muted,
    line: line ?? this.line,
    surface2: surface2 ?? this.surface2,
  );

  @override
  AppTones lerp(ThemeExtension<AppTones>? other, double t) {
    if (other is! AppTones) return this;
    return AppTones(
      success: Color.lerp(success, other.success, t) ?? success,
      info: Color.lerp(info, other.info, t) ?? info,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      rating: Color.lerp(rating, other.rating, t) ?? rating,
      pink: Color.lerp(pink, other.pink, t) ?? pink,
      pinkDeep: Color.lerp(pinkDeep, other.pinkDeep, t) ?? pinkDeep,
      goldDeep: Color.lerp(goldDeep, other.goldDeep, t) ?? goldDeep,
      muted: Color.lerp(muted, other.muted, t) ?? muted,
      line: Color.lerp(line, other.line, t) ?? line,
      surface2: Color.lerp(surface2, other.surface2, t) ?? surface2,
    );
  }
}
