import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/router/web_history.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/features/appearance/domain/entities/app_appearance.dart';
import 'package:rasa/features/appearance/presentation/bloc/appearance_bloc.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/language/presentation/bloc/language_bloc.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.router,
    required this.authBloc,
    required this.locationBloc,
    required this.languageBloc,
    required this.appearanceBloc,
    required this.savedBloc,
    this.inBrowser = kIsWeb,
  });

  final GoRouter router;

  /// The one app-wide AuthBloc, also given to [AppRouter].
  final AuthBloc authBloc;

  /// The one app-wide LocationBloc — every feed follows it.
  final LocationBloc locationBloc;

  /// The one app-wide LanguageBloc — every screen's words follow it.
  final LanguageBloc languageBloc;

  /// The one app-wide AppearanceBloc: light, dark or the phone's setting.
  final AppearanceBloc appearanceBloc;

  /// The one app-wide SavedBloc: places the user saved or opened.
  final SavedBloc savedBloc;

  /// The website rather than the phone app (`WebScope`). Tests set it.
  final bool inBrowser;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<LocationBloc>.value(value: locationBloc),
        BlocProvider<LanguageBloc>.value(value: languageBloc),
        BlocProvider<AppearanceBloc>.value(value: appearanceBloc),
        BlocProvider<SavedBloc>.value(value: savedBloc),
      ],
      // Sign-out deletes the user's places from the phone; read them again
      // whenever the user changes.
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (a, b) => a.user?.id != b.user?.id,
        listener: (context, _) =>
            context.read<SavedBloc>().add(const SavedStarted()),
        child: Builder(
          builder: (context) {
            final language = context.select(
              (LanguageBloc b) => b.state.language,
            );
            final appearance = context.select(
              (AppearanceBloc b) => b.state.appearance,
            );
            return MaterialApp.router(
              title: 'Relaxxify',
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: switch (appearance) {
                AppAppearance.system => ThemeMode.system,
                AppAppearance.light => ThemeMode.light,
                AppAppearance.dark => ThemeMode.dark,
              },
              debugShowCheckedModeBanner: false,
              // On the website Back closes the open page (web_history.dart).
              routeInformationProvider: inBrowser
                  ? SingleEntryRouteInformationProvider(
                      router.routeInformationProvider,
                    )
                  : router.routeInformationProvider,
              routeInformationParser: router.routeInformationParser,
              routerDelegate: router.routerDelegate,
              backButtonDispatcher: router.backButtonDispatcher,
              // On a computer a mouse drags rows sideways, like a finger.
              scrollBehavior: inBrowser ? const _WebScrollBehavior() : null,
              // Every route, sheet and dialog sits under the chosen language.
              builder: (context, child) => WebScope(
                inBrowser: inBrowser,
                child: AppStringsScope(
                  strings: AppStrings.of(language),
                  // The status bar follows the theme; a page with a photo or a
                  // drawing under it sets its own.
                  child: AnnotatedRegion<SystemUiOverlayStyle>(
                    value:
                        Theme.of(context).appBarTheme.systemOverlayStyle ??
                        SystemUiOverlayStyle.light,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Scrolling on the website: a mouse or a trackpad drags as a finger does,
/// so rows of cards move sideways without a touch screen.
class _WebScrollBehavior extends MaterialScrollBehavior {
  const _WebScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}
