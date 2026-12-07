import 'package:flutter/widgets.dart';

import 'app_strings.dart';

/// Puts the chosen language's [AppStrings] above every screen. `App` builds
/// it from the app-wide `LanguageBloc`, so a language change redraws every
/// screen that reads `context.l10n`.
class AppStringsScope extends InheritedWidget {
  const AppStringsScope({
    super.key,
    required this.strings,
    required super.child,
  });

  final AppStrings strings;

  /// The words for [context]. English when no scope is above it, e.g. in a
  /// widget test that pumps a page on its own.
  static AppStrings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStringsScope>()?.strings ??
      AppStrings.english;

  @override
  bool updateShouldNotify(AppStringsScope oldWidget) =>
      oldWidget.strings != strings;
}

extension AppStringsContext on BuildContext {
  /// Every word on screen, in the language the user picked (English by
  /// default): `context.l10n.spa.bookNow`.
  AppStrings get l10n => AppStringsScope.of(this);
}
