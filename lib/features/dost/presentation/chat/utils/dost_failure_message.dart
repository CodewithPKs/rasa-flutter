import 'package:rasa/core/app/failure.dart';

import '../../../domain/failures/dost_failures.dart';

/// What the chat says when a message could not be sent. Dost's own refusals
/// carry the server's words (written for people); anything else gets a
/// friendly line instead of a raw error.
String dostFailureMessage(Failure failure) => switch (failure) {
  DostLimitFailure() ||
  DostBusyFailure() ||
  DostOffFailure() => failure.message,
  NetworkFailure() =>
    'Net nahi mil raha 📶 — connection check karke dobara bhejo',
  _ => 'Arre yaar, kuch gadbad 😅 — dobara try karo',
};
