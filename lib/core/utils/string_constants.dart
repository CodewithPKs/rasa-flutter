abstract class StringConstants {
  /// The signed-in user's access token, saved by `AuthLocalDataSource` and
  /// sent by `NetworkingService` as the default `Authorization` header.
  static const String appAuthToken = 'auth.access_token';

  /// The long-lived refresh token. `AuthLocalDataSource` saves it; the
  /// networking layer's refresh interceptor reads and rotates it on a 401.
  static const String appRefreshToken = 'auth.refresh_token';

  /// The app language the user picked (`AppLanguage.code`), in `PrefUtils`.
  /// Written only by `LanguageLocalDataSource`; `NetworkingService` sends it
  /// to the API as the `X-App-Language` header.
  static const String appLanguage = 'app.language';

  /// Light, dark or the phone's own setting (`AppAppearance.code`), in
  /// `PrefUtils`. Written only by `AppearanceLocalDataSource`.
  static const String appAppearance = 'app.appearance';

  /// Saved and recently opened places, in `PrefUtils`. Written only by
  /// `SavedLocalDataSource` and deleted on sign-out.
  static const String savedPlaces = 'saved.places';
  static const String recentPlaces = 'saved.recent';
}
