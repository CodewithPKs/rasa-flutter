import 'dart:async';

/// App-wide session signals raised below the feature layer (the networking
/// refresh interceptor) and handled by composition code (bootstrap → AuthBloc).
class SessionEvents {
  final StreamController<void> _expired = StreamController<void>.broadcast();

  /// Fires when the refresh token is gone or rejected — the user must sign in again.
  Stream<void> get expired => _expired.stream;

  void notifyExpired() {
    if (!_expired.isClosed) _expired.add(null);
  }
}
