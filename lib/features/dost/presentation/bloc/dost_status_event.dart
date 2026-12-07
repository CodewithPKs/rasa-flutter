part of 'dost_status_bloc.dart';

sealed class DostStatusEvent {
  const DostStatusEvent();
}

/// Ask the server whether Dost is on (and read the consent flag).
class DostStatusRequested extends DostStatusEvent {
  const DostStatusRequested();
}

/// The person read what Dost is and accepted ("Got it, let’s go").
class DostConsentAccepted extends DostStatusEvent {
  const DostConsentAccepted();
}
