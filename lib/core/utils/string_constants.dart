abstract class StringConstants {
  /// The signed-in user's access token, saved by `AuthLocalDataSource` and
  /// sent by `NetworkingService` as the default `Authorization` header.
  static const String appAuthToken = 'auth.access_token';

  /// The long-lived refresh token. `AuthLocalDataSource` saves it; the
  /// networking layer's refresh interceptor reads and rotates it on a 401.
  static const String appRefreshToken = 'auth.refresh_token';
}
