import 'package:rasa/core/app/failure.dart';

/// Dost said no. The server writes its refusals for people, in the app
/// language, so each carries those words ([serverMessage]) to be shown as
/// they are. When none came, the chat says it in the app's own words
/// (`dostFailureMessage`); the default messages here are only for logs.
sealed class DostFailure extends Failure {
  DostFailure({String? message, required String fallback, super.code})
    : serverMessage = _said(message),
      super(message: _said(message) ?? fallback);

  /// The server's words; null when it sent none.
  final String? serverMessage;

  static String? _said(String? message) =>
      message == null || message.trim().isEmpty ? null : message;
}

/// Today's messages are used up (DOST_LIMIT).
class DostLimitFailure extends DostFailure {
  DostLimitFailure({super.message, super.code})
    : super(fallback: 'Today’s Dost messages are used up.');
}

/// Dost is resting or the AI is busy (DOST_RESTING, AI_BUSY, AI_ERROR). The
/// same message can be sent again in a bit.
class DostBusyFailure extends DostFailure {
  DostBusyFailure({super.message, super.code})
    : super(fallback: 'Dost could not answer right now.');
}

/// Dost is switched off on the server (DOST_OFF).
class DostOffFailure extends DostFailure {
  DostOffFailure({super.message, super.code})
    : super(fallback: 'Dost is switched off.');
}
