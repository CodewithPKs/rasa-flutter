part of 'privacy_bloc.dart';

sealed class PrivacyEvent {
  const PrivacyEvent();
}

class PrivacyOpened extends PrivacyEvent {
  const PrivacyOpened();
}

class PrivacySwitchToggled extends PrivacyEvent {
  const PrivacySwitchToggled(this.which, {required this.on});
  final PrivacySwitch which;
  final bool on;
}

/// The person read the disclosure and chose to share their contacts.
class HideFromContactsPressed extends PrivacyEvent {
  const HideFromContactsPressed();
}

class StopHidingFromContactsPressed extends PrivacyEvent {
  const StopHidingFromContactsPressed();
}
