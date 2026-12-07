part of 'safety_center_bloc.dart';

sealed class SafetyCenterEvent {
  const SafetyCenterEvent();
}

class SafetyCenterOpened extends SafetyCenterEvent {
  const SafetyCenterOpened();
}

/// The trusted-contacts screen saved a new list.
class SafetyContactsChanged extends SafetyCenterEvent {
  const SafetyContactsChanged(this.contacts);
  final List<TrustedContact> contacts;
}

/// The SOS button was held for 2 seconds.
class SosHeld extends SafetyCenterEvent {
  const SosHeld({this.context = 'safety_center', this.contextId});
  final String context;
  final String? contextId;
}

class SosClosed extends SafetyCenterEvent {
  const SosClosed();
}

class SosCallTapped extends SafetyCenterEvent {
  const SosCallTapped(this.number);
  final String number;
}

/// Text the location to every trusted contact at once (works without internet).
class SosTextTapped extends SafetyCenterEvent {
  const SosTextTapped(this.message);

  /// The SOS text, in the app language (`context.l10n.safety.sosMessage`).
  final String message;
}

class SosWhatsAppTapped extends SafetyCenterEvent {
  const SosWhatsAppTapped(this.contact, this.message);
  final TrustedContact contact;

  /// The SOS text, in the app language (`context.l10n.safety.sosMessage`).
  final String message;
}

class SosShareTapped extends SafetyCenterEvent {
  const SosShareTapped(this.message);

  /// The SOS text, in the app language (`context.l10n.safety.sosMessage`).
  final String message;
}
