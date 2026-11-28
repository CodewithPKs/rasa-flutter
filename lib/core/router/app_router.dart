import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/auth/presentation/login/pages/login_page.dart';
import 'package:rasa/features/shell/presentation/pages/home_shell.dart';
import 'package:rasa/features/startup/presentation/pages/splash_page.dart';

import 'app_routes.dart';
import 'navigator_keys.dart';

/// The app's router. Its redirect sends the user between splash, login and
/// home purely from [AuthBloc]'s status, and refreshes when that status
/// changes.
class AppRouter {
  AppRouter({required this.authBloc});

  final AuthBloc authBloc;

  late final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoute.splash.path,
    refreshListenable: _GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final status = authBloc.state.status;
      final loc = state.matchedLocation;

      if (status == AuthStatus.unknown) {
        return loc == AppRoute.splash.path ? null : AppRoute.splash.path;
      }
      if (status == AuthStatus.unauthenticated) {
        return loc == AppRoute.login.path ? null : AppRoute.login.path;
      }
      // Authenticated: keep them out of splash/login.
      if (loc == AppRoute.login.path || loc == AppRoute.splash.path) {
        return AppRoute.home.path;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoute.splash.path,
        name: AppRoute.splash.name,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoute.login.path,
        name: AppRoute.login.name,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoute.home.path,
        name: AppRoute.home.name,
        builder: (context, state) => const HomeShell(),
      ),
    ],
  );
}

/// Bridges a bloc stream to a `Listenable` for `refreshListenable`.
class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
