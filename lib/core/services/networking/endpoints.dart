import 'package:rasa/core/config/env.dart';

/// Every API path, relative to [ApiHost.api]'s base URL (which already includes
/// the `/api/v1` prefix). One class per host; paths use `{name}` for path params.
class Endpoints {
  static String baseUrlMain = Env.baseUrl;

  // ----- auth -----
  static const String requestOtp = '/auth/otp/request';
  static const String verifyOtp = '/auth/otp/verify';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';

  // ----- app health -----
  static const String clientErrors = '/client-errors';

  // ----- spas -----
  static const String spas = '/spas';
  static const String spaById = '/spas/{id}';
  static const String spaAvailability = '/spas/{id}/availability';

  // ----- bookings -----
  static const String bookingQuote = '/bookings/quote';
  static const String bookings = '/bookings';
  static const String bookingCancel = '/bookings/{id}/cancel';

  // ----- dating -----
  static const String datingFeed = '/dating/feed';
  static const String datingSwipe = '/dating/swipe';
  static const String datingMatches = '/dating/matches';

  // ----- chat -----
  static const String conversations = '/chat/conversations';
  static const String conversationMessages =
      '/chat/conversations/{id}/messages';
  static const String chatMessages = '/chat/messages';

  // ----- payments -----
  static const String paymentCheckout = '/payments/checkout';
  static const String paymentVerify = '/payments/verify';

  // ----- subscriptions -----
  static const String plans = '/subscriptions/plans';

  // ----- dating extras -----
  static const String datingLikedMe = '/dating/liked-me';
  static const String datingLimits = '/dating/limits';
  static const String datingRewind = '/dating/rewind';

  // ----- safety (always free) -----
  static const String safetyReports = '/safety/reports';
  static const String safetyBlocks = '/safety/blocks';
  static const String safetyBlock = '/safety/blocks/{userId}';
  static const String safetyTrustedContacts = '/safety/trusted-contacts';
  static const String safetySos = '/safety/sos';

  // ----- verification -----
  static const String verificationMe = '/verification/me';
  static const String verificationChallenge = '/verification/selfie/challenge';
  static const String verificationSelfie = '/verification/selfie';
  static const String verificationId = '/verification/id';
}
