/// Every bundled asset path. The photos are mood images for the app's own
/// areas (sign-in, empty states); they never stand in for a real listing.
abstract final class AppAssets {
  static const String welcomePhoto = 'assets/images/welcome.jpg';
  static const String spaPhoto = 'assets/images/spa.jpg';
  static const String eveningPhoto = 'assets/images/evening.jpg';
  static const String staysPhoto = 'assets/images/stays.jpg';
  static const String duskPhoto = 'assets/images/dusk.jpg';
  static const String rooftopPhoto = 'assets/images/rooftop.jpg';

  /// A QR code of https://jiifto.in/rasa/get, the server's link to the app's
  /// download (`APP_DOWNLOAD_URL`). Draw it again if the website moves.
  static const String getAppQr = 'assets/images/get_app_qr.png';
}
