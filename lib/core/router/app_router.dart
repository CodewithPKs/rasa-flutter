import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/web/web_gate_frame.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/auth/presentation/login/pages/login_page.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/pages/location_onboarding_page.dart';
import 'package:rasa/features/shell/presentation/pages/home_shell.dart';
import 'package:rasa/features/startup/presentation/pages/splash_page.dart';

import 'app_routes.dart';
import 'navigator_keys.dart';

/// The app's router. Its redirect is driven only by [AuthBloc] and
/// [LocationBloc]: splash until the opening has played and both are restored → login when signed out →
/// location onboarding until a location is set → home.
class AppRouter {
  AppRouter({required this.authBloc, required this.locationBloc});

  final AuthBloc authBloc;
  final LocationBloc locationBloc;

  /// The splash plays to its end once per start, however fast the session
  /// was restored.
  final ValueNotifier<bool> _openingDone = ValueNotifier(false);

  late final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoute.splash.path,
    refreshListenable: Listenable.merge([
      _openingDone,
      _GoRouterRefreshStream([authBloc.stream, locationBloc.stream]),
    ]),
    redirect: (context, state) {
      final auth = authBloc.state.status;
      final loc = locationBloc.state.status;
      final at = state.matchedLocation;

      String? go(AppRoute r) => at == r.path ? null : r.path;

      if (!_openingDone.value ||
          auth == AuthStatus.unknown ||
          loc == LocationStatus.unknown) {
        return go(AppRoute.splash);
      }
      if (auth == AuthStatus.unauthenticated) return go(AppRoute.login);
      if (loc == LocationStatus.none) return go(AppRoute.locationOnboarding);

      // Signed in and located: keep them out of the gate screens.
      const gates = {'/splash', '/login', '/onboarding/location'};
      return gates.contains(at) ? AppRoute.home.path : null;
    },
    routes: [
      GoRoute(
        path: AppRoute.splash.path,
        name: AppRoute.splash.name,
        builder: (context, state) =>
            SplashPage(onFinished: () => _openingDone.value = true),
      ),
      GoRoute(
        path: AppRoute.login.path,
        name: AppRoute.login.name,
        pageBuilder: (_, state) =>
            _fadeIn(state, const WebGateFrame(child: LoginPage())),
      ),
      GoRoute(
        path: AppRoute.locationOnboarding.path,
        name: AppRoute.locationOnboarding.name,
        pageBuilder: (_, state) =>
            _fadeIn(state, const WebGateFrame(child: LocationOnboardingPage())),
      ),
      GoRoute(
        path: AppRoute.home.path,
        name: AppRoute.home.name,
        pageBuilder: (_, state) => _fadeIn(state, const HomeShell()),
      ),
    ],
  );
}

/// The gate screens and home dissolve into each other.
Page<void> _fadeIn(GoRouterState state, Widget child) => CustomTransitionPage(
  key: state.pageKey,
  transitionDuration: AppMotion.page,
  child: child,
  transitionsBuilder: (_, animation, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: AppMotion.curve),
    child: child,
  ),
);

/// Bridges one or more bloc streams to a `Listenable` for `refreshListenable`.
class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(List<Stream<dynamic>> streams) {
    notifyListeners();
    _subs = [
      for (final s in streams)
        s.asBroadcastStream().listen((_) => notifyListeners()),
    ];
  }

  late final List<StreamSubscription<dynamic>> _subs;

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
