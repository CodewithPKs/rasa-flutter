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

  // ----- account -----
  static const String account = '/account';
  static const String accountDeletion = '/account/deletion';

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
  static const String safetyHiddenContacts = '/safety/hidden-contacts';
  static const String spaReviews = '/spas/{id}/reviews';
  static const String stayReviews = '/stays/{id}/reviews';
  static const String reviewSpaVisit = '/bookings/{id}/review';
  static const String reviewStay = '/stays/trips/{id}/review';
  static const String reviewGuest = '/host/bookings/{id}/review';
  static const String myProfile = '/profiles/me';
  static const String myProfilePreferences = '/profiles/me/preferences';

  // ----- verification -----
  static const String verificationMe = '/verification/me';
  static const String verificationChallenge = '/verification/selfie/challenge';
  static const String verificationSelfie = '/verification/selfie';
  static const String verificationId = '/verification/id';

  // ----- stays (guest)
  static const String stays = '/stays';
  static const String stayById = '/stays/{id}';
  static const String stayQuote = '/stays/{id}/quote';
  static const String stayBook = '/stays/{id}/bookings';
  static const String stayTrips = '/stays/trips';
  static const String stayTrip = '/stays/trips/{id}';
  static const String stayTripCancel = '/stays/trips/{id}/cancel';

  // ----- stays (host)
  static const String hostStatus = '/host/status';
  static const String hostStays = '/host/stays';
  static const String hostStay = '/host/stays/{id}';
  static const String hostStayPublish = '/host/stays/{id}/publish';
  static const String hostStayPause = '/host/stays/{id}/pause';
  static const String hostStayResume = '/host/stays/{id}/resume';
  static const String hostStayBlocked = '/host/stays/{id}/blocked-dates';
  static const String hostBookings = '/host/bookings';
  static const String hostBookingAccept = '/host/bookings/{id}/accept';
  static const String hostBookingDecline = '/host/bookings/{id}/decline';
  static const String hostBookingCancel = '/host/bookings/{id}/cancel';
  static const String hostBookingCheckIn = '/host/bookings/{id}/check-in';
  static const String hostEarnings = '/host/earnings';
  static const String hostPayout = '/host/payout';

  // ----- notifications (the bell)
  static const String notifications = '/notifications';
  static const String notificationsUnread = '/notifications/unread';
  static const String notificationsRead = '/notifications/read';
  static const String notificationRead = '/notifications/{id}/read';

  static const String notificationDevices = '/notifications/devices';

  // ----- hosting an event
  static const String hostedEvents = '/events/organiser/events';
  static const String eventCheckIn = '/events/{id}/check-in';

  // ----- my bookings
  static const String myTickets = '/events/tickets/mine';

  // ----- rasa dost (the AI companion; chats stay on the phone)
  static const String dost = '/dost';
  static const String dostChat = '/dost/chat';
  static const String dostReport = '/dost/report';
}
