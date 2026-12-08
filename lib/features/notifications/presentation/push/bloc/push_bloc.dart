import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/push_message.dart';
import '../../../domain/usecases/push_usecases.dart';

part 'push_event.dart';
part 'push_state.dart';

/// Turns push on for the signed-in user and hands over what arrives.
class PushBloc extends Bloc<PushEvent, PushState> {
  PushBloc({required EnablePush enablePush, required WatchPush watchPush})
    : _enable = enablePush,
      _watch = watchPush,
      super(const PushState()) {
    on<PushStarted>(_onStarted);
  }

  final EnablePush _enable;
  final WatchPush _watch;

  Future<void> _onStarted(PushStarted event, Emitter<PushState> emit) async {
    // A failure is retried at the next start; there is nothing to tell.
    final enabling = _enable(const NoParams());
    await emit.forEach(
      _watch(),
      onData: (m) => PushState(message: m, tick: state.tick + 1),
    );
    await enabling;
  }
}
