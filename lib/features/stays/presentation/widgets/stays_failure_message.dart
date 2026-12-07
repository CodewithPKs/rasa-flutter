import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';

/// What a stays screen says about [failure], in [words]' language.
///
/// The server writes its messages for people, so they are shown as they
/// are. No internet, and an answer that came without a message, get the
/// app's own words. [fallback] is said when there is no failure to explain.
String staysFailureMessage(
  AppStrings words,
  Failure? failure, {
  required String fallback,
}) {
  if (failure == null) return fallback;
  if (failure is NetworkFailure) return words.common.noInternet;
  final message = failure.message.trim();
  return message.isEmpty ? words.common.somethingBroke : message;
}
