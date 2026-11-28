import 'package:get_it/get_it.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/services/secure_storage/device_secure_storage.dart';
import 'package:rasa/core/services/secure_storage/secure_storage.dart';
import 'package:rasa/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:rasa/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:rasa/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:rasa/features/auth/domain/repositories/auth_repository.dart';
import 'package:rasa/features/auth/domain/usecases/request_otp.dart';
import 'package:rasa/features/auth/domain/usecases/restore_session.dart';
import 'package:rasa/features/auth/domain/usecases/sign_out.dart';
import 'package:rasa/features/auth/domain/usecases/verify_otp.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';

final GetIt sl = GetIt.instance;

/// Called once by `bootstrap()`, after `Env.load()` and the storage `init()`s.
void configureDependencies() {
  _registerCore();
  _registerAuthData();
  registerAuthFeature();
}

void _registerCore() {
  sl
    ..registerLazySingleton<PrefUtils>(PrefUtils.new)
    ..registerLazySingleton<SecureStorage>(DeviceSecureStorage.new)
    ..registerLazySingleton<Networking>(
      () => NetworkingService(secureStorage: sl()),
    );
}

void _registerAuthData() {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(secureStorage: sl(), prefs: sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: sl(), local: sl()),
    );
}

/// The auth use cases and the app-wide [AuthBloc]. Depends only on
/// [AuthRepository], so a test can register a fake one and call this.
void registerAuthFeature() {
  sl
    ..registerLazySingleton(() => RequestOtp(sl()))
    ..registerLazySingleton(() => VerifyOtp(sl()))
    ..registerLazySingleton(() => RestoreSession(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerLazySingleton(
      () => AuthBloc(
        requestOtp: sl(),
        verifyOtp: sl(),
        restoreSession: sl(),
        signOut: sl(),
      ),
    );
}
