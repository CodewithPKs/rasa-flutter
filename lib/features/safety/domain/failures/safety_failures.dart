import 'package:rasa/core/app/failure.dart';

/// The person said no to reading contacts (or turned it off in Settings).
class ContactsPermissionFailure extends Failure {
  ContactsPermissionFailure({
    super.message =
        'Contacts permission is off. Allow it in Settings → Apps → Relaxxify → '
        'Permissions, then try again.',
  });
}

/// The address book has no usable phone numbers.
class NoContactsFailure extends Failure {
  NoContactsFailure({
    super.message = 'No phone numbers found in your contacts.',
  });
}
