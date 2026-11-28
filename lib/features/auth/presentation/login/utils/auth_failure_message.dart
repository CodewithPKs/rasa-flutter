import 'package:rasa/core/app/failure.dart';

/// The user-facing text for an auth failure. All auth failures already carry a
/// human message (from the server or a sensible default), so return it.
String authFailureMessage(Failure failure) => failure.message;
