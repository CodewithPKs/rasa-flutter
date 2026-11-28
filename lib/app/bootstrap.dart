import 'package:flutter/widgets.dart';
import 'package:rasa/app/app.dart';
import 'package:rasa/core/config/env.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/router/app_router.dart';
import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/services/secure_storage/device_secure_storage.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Env.load();
  await PrefUtils().init();
  await DeviceSecureStorage.init();
  configureDependencies();

  // One AuthBloc for the whole app and the router redirect.
  final authBloc = sl<AuthBloc>()..add(const AuthStatusRequested());

  runApp(
    App(
      authBloc: authBloc,
      router: AppRouter(authBloc: authBloc).router,
    ),
  );
}
