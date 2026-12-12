import 'package:flutter/foundation.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/app/usage_observer.dart';
import 'package:rasa/core/services/firebase/firebase_setup.dart';
import 'package:rasa/core/services/usage/usage_stats.dart';
import 'package:rasa/features/notifications/domain/usecases/push_usecases.dart';
import 'package:rasa/app/app.dart';
import 'package:rasa/core/config/env.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/router/app_router.dart';
import 'package:rasa/core/services/error_reporter.dart';
import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/services/secure_storage/device_secure_storage.dart';
import 'package:rasa/core/services/session_events.dart';
import 'package:rasa/core/widgets/app_error_fallback.dart';
import 'package:rasa/features/appearance/presentation/bloc/appearance_bloc.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/language/presentation/bloc/language_bloc.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // On the website the browser's Back closes the open page
  // (core/router/web_history.dart).
  if (kIsWeb) await SystemNavigator.selectSingleEntryHistory();
  await Env.load();
  await PrefUtils().init();
  await DeviceSecureStorage.init();
  await initFirebase();
  configureDependencies();
  _catchErrors(sl<ErrorReporter>());
  if (firebaseOn) {
    Bloc.observer = UsageObserver(
      FirebaseUsageStats(FirebaseAnalytics.instance),
    );
  }

  // One AuthBloc + one LocationBloc for the whole app and the router redirect,
  // and one LanguageBloc that every screen's words follow.
  final authBloc = sl<AuthBloc>()..add(const AuthStatusRequested());
  final locationBloc = sl<LocationBloc>()..add(const LocationStarted());
  final languageBloc = sl<LanguageBloc>()..add(const LanguageStarted());
  final appearanceBloc = sl<AppearanceBloc>()..add(const AppearanceStarted());
  final savedBloc = sl<SavedBloc>()..add(const SavedStarted());

  // However someone was signed out, also while offline last time, this phone
  // stops getting their notifications.
  authBloc.stream
      .map((s) => s.status)
      .distinct()
      .where((s) => s == AuthStatus.unauthenticated)
      .listen((_) => sl<DisablePush>()());

  // The networking layer refreshes expired access tokens on its own; only when
  // the refresh token itself is dead does the user have to sign in again.
  sl<SessionEvents>().expired.listen(
    (_) => authBloc.add(const AuthSignedOutByServer()),
  );

  runApp(
    App(
      authBloc: authBloc,
      locationBloc: locationBloc,
      languageBloc: languageBloc,
      appearanceBloc: appearanceBloc,
      savedBloc: savedBloc,
      router: AppRouter(authBloc: authBloc, locationBloc: locationBloc).router,
    ),
  );
}

/// Every uncaught error is reported to the server. In release builds a
/// widget that fails to build shows [AppErrorFallback] instead of a grey box.
void _catchErrors(ErrorReporter reporter) {
  final present = FlutterError.onError;
  FlutterError.onError = (details) {
    present?.call(details);
    reporter.report(
      details.exception,
      details.stack,
      context: details.context?.toDescription() ?? details.library ?? '',
    );
  };
  WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
    reporter.report(error, stack, context: 'uncaught', fatal: true);
    return true;
  };
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const AppErrorFallback();
  }
}
