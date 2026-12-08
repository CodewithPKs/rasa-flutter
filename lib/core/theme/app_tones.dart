import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The colours of Rasa's own drawings, the same in both themes.
@immutable
class HeatColors {
  const HeatColors();

  Color get night => AppColors.night;
  Color get red => AppColors.red;
  Color get pink => AppColors.pink;
  Color get wine => AppColors.wine;
  Color get champagne => AppColors.champagne;

  /// The fill of the main button and of "like": red into magenta.
  LinearGradient get fire =>
      const LinearGradient(colors: [AppColors.red, AppColors.magenta]);
}

/// Colours that say *why* something happened, beyond what the [ColorScheme]
/// offers. Read them with `AppTones.of(context)`. Registered on both themes
/// by `AppTheme`, so widgets need no brightness checks.
@immutable
class AppTones extends ThemeExtension<AppTones> {
  const AppTones({
    required this.success,
    required this.info,
    required this.warning,
    required this.rating,
    required this.accentText,
    required this.floating,
    required this.lifted,
    required this.aura,
    required this.bar,
    this.art = const HeatColors(),
    this.onPhoto = AppColors.onPhoto,
    this.photoShade = AppColors.photoShade,
  });

  static const AppTones dark = AppTones(
    success: AppColors.darkSuccess,
    info: AppColors.darkSage,
    warning: AppColors.darkWarning,
    rating: AppColors.champagne,
    accentText: AppColors.darkAccentText,
    floating: [],
    lifted: [],
    aura: AppColors.darkAura,
    bar: AppColors.darkBar,
  );

  static const AppTones light = AppTones(
    success: AppColors.lightSuccess,
    info: AppColors.lightSage,
    warning: AppColors.lightWarning,
    rating: AppColors.lightWarning,
    accentText: AppColors.lightAccentText,
    floating: [
      BoxShadow(color: Color(0x1F5A0A22), blurRadius: 32, offset: Offset(0, 8)),
    ],
    lifted: [
      BoxShadow(
        color: Color(0x24B80A33),
        blurRadius: 24,
        offset: Offset(0, 10),
      ),
    ],
    aura: AppColors.lightAura,
    bar: AppColors.lightBar,
  );

  final Color success;
  final Color info;
  final Color warning;
  final Color rating;

  /// The red accent as text or a line icon. `colorScheme.primary` is the
  /// accent as a fill; on the dark theme it is too deep to read as text.
  final Color accentText;

  /// The colours of the drawings and of the main button.
  final HeatColors art;

  /// Text and icons on a photo.
  final Color onPhoto;

  /// The shade laid over a photo so [onPhoto] text stays readable.
  final Color photoShade;

  /// The shadow of things that truly float (the navigation bar, a sticky
  /// action bar). None on the dark theme, where a lighter surface does it.
  final List<BoxShadow> floating;

  /// The shadow of a card that can be opened. None on the dark theme.
  final List<BoxShadow> lifted;

  /// The warmth a page opens with; it fades into the page (`PageAura`).
  final Color aura;

  /// The navigation bar, dark in both themes; `art.champagne` goes on it.
  final Color bar;

  /// The light under something in the fire gradient.
  List<BoxShadow> get glow => [
    BoxShadow(
      color: art.pink.withValues(alpha: 0.34),
      blurRadius: 22,
      offset: const Offset(0, 8),
    ),
  ];

  static AppTones of(BuildContext context) =>
      Theme.of(context).extension<AppTones>() ?? dark;

  @override
  AppTones copyWith({
    Color? success,
    Color? info,
    Color? warning,
    Color? rating,
    Color? accentText,
    Color? onPhoto,
    Color? photoShade,
    List<BoxShadow>? floating,
    List<BoxShadow>? lifted,
    Color? aura,
    Color? bar,
  }) => AppTones(
    success: success ?? this.success,
    info: info ?? this.info,
    warning: warning ?? this.warning,
    rating: rating ?? this.rating,
    accentText: accentText ?? this.accentText,
    art: art,
    onPhoto: onPhoto ?? this.onPhoto,
    photoShade: photoShade ?? this.photoShade,
    floating: floating ?? this.floating,
    lifted: lifted ?? this.lifted,
    aura: aura ?? this.aura,
    bar: bar ?? this.bar,
  );

  @override
  AppTones lerp(ThemeExtension<AppTones>? other, double t) {
    if (other is! AppTones) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AppTones(
      success: mix(success, other.success),
      info: mix(info, other.info),
      warning: mix(warning, other.warning),
      rating: mix(rating, other.rating),
      accentText: mix(accentText, other.accentText),
      onPhoto: mix(onPhoto, other.onPhoto),
      photoShade: mix(photoShade, other.photoShade),
      floating: BoxShadow.lerpList(floating, other.floating, t) ?? floating,
      lifted: BoxShadow.lerpList(lifted, other.lifted, t) ?? lifted,
      aura: mix(aura, other.aura),
      bar: mix(bar, other.bar),
    );
  }
}
