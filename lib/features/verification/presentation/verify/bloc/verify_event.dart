part of 'verify_bloc.dart';

sealed class VerifyEvent {
  const VerifyEvent();
}

class VerifyOpened extends VerifyEvent {
  const VerifyOpened();
}

/// "Start" — fetch a pose to copy.
class VerifyStarted extends VerifyEvent {
  const VerifyStarted();
}

class SelfieTaken extends VerifyEvent {
  const SelfieTaken(this.path);
  final String path;
}

class SelfieRetaken extends VerifyEvent {
  const SelfieRetaken();
}

class SelfieSent extends VerifyEvent {
  const SelfieSent();
}
