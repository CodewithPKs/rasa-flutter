import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../domain/entities/dating_entities.dart';
import '../../domain/usecases/dating_usecases.dart';

part 'discover_event.dart';
part 'discover_state.dart';

class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  DiscoverBloc({required GetDatingFeed getFeed, required SwipeProfile swipe})
    : _getFeed = getFeed,
      _swipe = swipe,
      super(const DiscoverState()) {
    on<DiscoverRequested>(_onRequested);
    on<DiscoverSwiped>(_onSwiped);
  }

  final GetDatingFeed _getFeed;
  final SwipeProfile _swipe;

  Future<void> _onRequested(
    DiscoverRequested e,
    Emitter<DiscoverState> emit,
  ) async {
    emit(state.copyWith(status: DiscoverStatus.loading));
    final res = await _getFeed(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(status: DiscoverStatus.failure, failure: () => f),
      ),
      (list) => emit(
        state.copyWith(status: DiscoverStatus.ready, profiles: list, index: 0),
      ),
    );
  }

  Future<void> _onSwiped(DiscoverSwiped e, Emitter<DiscoverState> emit) async {
    final current = state.current;
    if (current == null) return;
    // Advance immediately for a snappy deck.
    emit(state.copyWith(index: state.index + 1));
    if (e.type == 'pass') {
      await _swipe(SwipeParams(toUser: current.userId, type: 'pass'));
      return;
    }
    final res = await _swipe(SwipeParams(toUser: current.userId, type: e.type));
    res.match((f) => null, (r) {
      if (r.matched) {
        emit(
          state.copyWith(
            matchedProfile: () => current,
            matchedConversationId: () => r.conversationId,
            matchTick: state.matchTick + 1,
          ),
        );
      }
    });
  }
}
