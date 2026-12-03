import 'package:rasa/core/app/failure.dart';

/// Today's messages are used up (DOST_LIMIT). Carries the server's words.
class DostLimitFailure extends Failure {
  DostLimitFailure({String? message, super.code})
    : super(
        message:
            message ?? 'Aaj ke messages ho gaye — raat 12 baje reset honge 🌙',
      );
}

/// Dost is resting or the AI is busy (DOST_RESTING, AI_BUSY, AI_ERROR). The
/// same message can be sent again in a bit. Carries the server's words.
class DostBusyFailure extends Failure {
  DostBusyFailure({String? message, super.code})
    : super(
        message:
            message ??
            'Dost se abhi baat nahi ho pa rahi — thodi der mein try karo',
      );
}

/// Dost is switched off on the server (DOST_OFF). Carries the server's words.
class DostOffFailure extends Failure {
  DostOffFailure({String? message, super.code})
    : super(message: message ?? 'Dost abhi band hai');
}
