import 'package:rasa/core/app/failure.dart';

/// The profile can't be saved yet: name, an 18+ birthday and gender come
/// first. The words on screen come from `ProfileStrings.basicsFirst`.
class ProfileBasicsMissingFailure extends Failure {
  ProfileBasicsMissingFailure({
    super.message = 'Name, an 18+ birthday and gender are needed first.',
  });
}
