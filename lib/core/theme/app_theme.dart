import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_tokens.dart';
import 'app_tones.dart';

/// Rasa's two themes: [dark] "After dark" and [light] "Skin".
///
/// Type: Plus Jakarta Sans for the interface, heavy italic Playfair Display for
/// the moments with heat (`display*` and `headline*` styles). Both are bundled.
abstract final class AppTheme {
  static const double fontSizeFactor = 1.0;

  /// The loud voice: greetings, names of places, confirmations. Never for
  /// buttons, labels, prices, forms or chat.
  static const String displayFontFamily = 'Playfair Display';

  static const String _uiFont = 'Plus Jakarta Sans';

  static final ThemeData dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkAccent,
      onPrimary: AppColors.onAccent,
      primaryContainer: AppColors.darkAccentSoft,
      onPrimaryContainer: AppColors.darkText,
      secondary: AppColors.darkSage,
      onSecondary: AppColors.darkBackground,
      secondaryContainer: AppColors.darkSageSoft,
      onSecondaryContainer: AppColors.darkText,
      tertiary: AppColors.darkAccentText,
      onTertiary: AppColors.darkBackground,
      tertiaryContainer: AppColors.darkAccent,
      onTertiaryContainer: AppColors.onAccent,
      surface: AppColors.darkBackground,
      onSurface: AppColors.darkText,
      surfaceContainerLowest: AppColors.darkBackground,
      surfaceContainerLow: AppColors.darkSecondary,
      surfaceContainer: AppColors.darkSecondary,
      surfaceContainerHigh: AppColors.darkElevated,
      surfaceContainerHighest: AppColors.darkHighest,
      onSurfaceVariant: AppColors.darkMuted,
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkHairline,
      error: AppColors.darkDanger,
      onError: AppColors.darkBackground,
      errorContainer: AppColors.darkDangerSoft,
      onErrorContainer: AppColors.darkText,
      inverseSurface: AppColors.lightBackground,
      onInverseSurface: AppColors.lightText,
      surfaceTint: Colors.transparent,
    ),
    AppTones.dark,
  );

  static final ThemeData light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.lightAccent,
      onPrimary: AppColors.onAccent,
      primaryContainer: AppColors.lightAccentSoft,
      onPrimaryContainer: AppColors.lightText,
      secondary: AppColors.lightSage,
      onSecondary: AppColors.lightElevated,
      secondaryContainer: AppColors.lightSageSoft,
      onSecondaryContainer: AppColors.lightText,
      tertiary: AppColors.lightAccentText,
      onTertiary: AppColors.lightElevated,
      tertiaryContainer: AppColors.lightAccent,
      onTertiaryContainer: AppColors.onAccent,
      surface: AppColors.lightBackground,
      onSurface: AppColors.lightText,
      surfaceContainerLowest: AppColors.lightElevated,
      surfaceContainerLow: AppColors.lightElevated,
      surfaceContainer: AppColors.lightSecondary,
      surfaceContainerHigh: AppColors.lightSecondary,
      surfaceContainerHighest: AppColors.lightHighest,
      onSurfaceVariant: AppColors.lightMuted,
      outline: AppColors.lightOutline,
      outlineVariant: AppColors.lightHairline,
      error: AppColors.lightDanger,
      onError: AppColors.lightElevated,
      errorContainer: AppColors.lightDangerSoft,
      onErrorContainer: AppColors.lightText,
      inverseSurface: AppColors.darkElevated,
      onInverseSurface: AppColors.darkText,
      surfaceTint: Colors.transparent,
    ),
    AppTones.light,
  );

  static ThemeData _build(ColorScheme colors, AppTones tones) {
    final text = _textTheme(colors);
    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      colorScheme: colors,
      fontFamily: _uiFont,
      textTheme: text,
      scaffoldBackgroundColor: colors.surface,
      canvasColor: colors.surface,
      extensions: [tones],
      splashFactory: InkSparkle.splashFactory,
      splashColor: colors.onSurface.withValues(alpha: 0.06),
      highlightColor: colors.onSurface.withValues(alpha: 0.04),
      iconTheme: IconThemeData(color: colors.onSurface, size: 24),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: colors.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.onSurface,
        unselectedLabelColor: colors.onSurfaceVariant,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
        indicatorColor: colors.primary,
        dividerColor: colors.outlineVariant,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tones.accentText,
          textStyle: text.labelLarge,
          minimumSize: const Size(48, 48),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: colors.onInverseSurface,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.lg),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceContainerLow,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? colors.onPrimary
              : colors.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? colors.primary
              : colors.surfaceContainerHighest,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? colors.primary
              : colors.outline,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.surfaceContainerHighest,
      ),
      // Computers (the website) move like Android.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextTheme _textTheme(ColorScheme colors) {
    TextStyle serif(double size, double line) => TextStyle(
      fontFamily: displayFontFamily,
      fontSize: size * fontSizeFactor,
      height: line / size,
      fontWeight: FontWeight.w800,
      fontStyle: FontStyle.italic,
      letterSpacing: -0.4,
      color: colors.brightness == Brightness.light
          ? AppColors.lightDisplay
          : colors.onSurface,
    );
    TextStyle sans(double size, double line, FontWeight weight) => TextStyle(
      fontFamily: _uiFont,
      fontSize: size * fontSizeFactor,
      height: line / size,
      fontWeight: weight,
      letterSpacing: 0,
      color: colors.onSurface,
    );
    const regular = FontWeight.w400;
    const medium = FontWeight.w500;
    const semibold = FontWeight.w600;
    return TextTheme(
      displayLarge: serif(44, 50),
      displayMedium: serif(40, 46),
      displaySmall: serif(34, 38),
      headlineLarge: serif(30, 34),
      headlineMedium: serif(26, 30),
      headlineSmall: serif(22, 27),
      titleLarge: sans(19, 24, FontWeight.w700),
      titleMedium: sans(16, 22, semibold),
      titleSmall: sans(14, 20, semibold),
      bodyLarge: sans(16, 24, regular),
      bodyMedium: sans(14.5, 21, regular),
      bodySmall: sans(13, 19, regular),
      labelLarge: sans(14, 20, semibold),
      labelMedium: sans(12, 16, medium),
      labelSmall: sans(12, 16, medium),
    );
  }
}
