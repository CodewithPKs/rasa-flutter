import 'package:rasa/core/app/failure.dart';

/// Something unfinished turned up after the page was opened.
class DeletionBlockedFailure extends Failure {
  DeletionBlockedFailure({
    super.message = 'Something has to be finished first.',
    super.code = 409,
  });
}
