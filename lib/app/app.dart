import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/language/presentation/bloc/language_bloc.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.router,
    required this.authBloc,
    required this.locationBloc,
    required this.languageBloc,
  });

  final GoRouter router;

  /// The one app-wide AuthBloc, also given to [AppRouter].
  final AuthBloc authBloc;

  /// The one app-wide LocationBloc — every feed follows it.
  final LocationBloc locationBloc;

  /// The one app-wide LanguageBloc — every screen's words follow it.
  final LanguageBloc languageBloc;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<LocationBloc>.value(value: locationBloc),
        BlocProvider<LanguageBloc>.value(value: languageBloc),
      ],
      child: BlocBuilder<LanguageBloc, LanguageState>(
        builder: (context, language) => MaterialApp.router(
          title: 'Rasa',
          theme: AppTheme.dark,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          // Every route, sheet and dialog sits under the chosen language.
          builder: (context, child) => AppStringsScope(
            strings: AppStrings.of(language.language),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
