import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';

/// Counts which steps of the app people reach. Only a name is ever sent: no
/// user, phone, city, search, message, profile or booking.
abstract interface class UsageStats {
  void count(String name);
}

class FirebaseUsageStats implements UsageStats {
  FirebaseUsageStats(this._analytics);
  final FirebaseAnalytics _analytics;

  @override
  void count(String name) =>
      unawaited(_analytics.logEvent(name: name).catchError((_) {}));
}
