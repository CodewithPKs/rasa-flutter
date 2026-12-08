import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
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
  await Env.load();
  await PrefUtils().init();
  await DeviceSecureStorage.init();
  configureDependencies();
  _catchErrors(sl<ErrorReporter>());

  // One AuthBloc + one LocationBloc for the whole app and the router redirect,
  // and one LanguageBloc that every screen's words follow.
  final authBloc = sl<AuthBloc>()..add(const AuthStatusRequested());
  final locationBloc = sl<LocationBloc>()..add(const LocationStarted());
  final languageBloc = sl<LanguageBloc>()..add(const LanguageStarted());
  final appearanceBloc = sl<AppearanceBloc>()..add(const AppearanceStarted());
  final savedBloc = sl<SavedBloc>()..add(const SavedStarted());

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
