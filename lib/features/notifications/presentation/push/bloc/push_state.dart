part of 'push_bloc.dart';

class PushState extends Equatable {
  const PushState({this.message, this.tick = 0});

  final PushMessage? message;

  /// Changes with every message.
  final int tick;

  @override
  List<Object?> get props => [message, tick];
}
