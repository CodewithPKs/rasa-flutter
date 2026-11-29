import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.router,
    required this.authBloc,
    required this.locationBloc,
  });

  final GoRouter router;

  /// The one app-wide AuthBloc, also given to [AppRouter].
  final AuthBloc authBloc;

  /// The one app-wide LocationBloc — every feed follows it.
  final LocationBloc locationBloc;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<LocationBloc>.value(value: locationBloc),
      ],
      child: MaterialApp.router(
        title: 'Rasa',
        theme: AppTheme.dark,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        debugShowCheckedModeBanner: false,
        routerConfig: router,
      ),
    );
  }
}
