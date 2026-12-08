part of 'push_bloc.dart';

sealed class PushEvent {
  const PushEvent();
}

class PushStarted extends PushEvent {
  const PushStarted();
}
