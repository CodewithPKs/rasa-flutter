import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';
import 'package:rasa/features/profile/domain/entities/my_profile.dart';
import 'package:rasa/features/profile/domain/usecases/my_profile_usecases.dart';

import '../../domain/entities/dating_entities.dart';
import '../../domain/usecases/dating_usecases.dart';

part 'discover_event.dart';
part 'discover_state.dart';

/// Discover is gated: your own profile must be complete (photo, bio, vibes)
/// before you can see anyone — that's what keeps the pool real.
class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  DiscoverBloc({
    required GetDatingFeed getFeed,
    required SwipeProfile swipe,
    required GetMyProfile getMyProfile,
    required RewindSwipe rewind,
  }) : _getFeed = getFeed,
       _swipe = swipe,
       _getMyProfile = getMyProfile,
       _rewind = rewind,
       super(const DiscoverState()) {
    on<DiscoverRequested>(_onRequested);
    on<DiscoverSwiped>(_onSwiped);
    on<DiscoverRewindPressed>(_onRewind);
    on<DiscoverProfileRemoved>(_onRemoved);
  }

  final GetDatingFeed _getFeed;
  final SwipeProfile _swipe;
  final GetMyProfile _getMyProfile;
  final RewindSwipe _rewind;

  /// Server codes that mean "you hit today's cap" — Plus lifts it.
  static const _limitCodes = {
    'LIKE_LIMIT',
    'SUPER_LIKE_LIMIT',
    'PLUS_REQUIRED',
  };

  DiscoverState _notice(Failure f) => state.copyWith(
    notice: () => f.message,
    noticeUpsell: f is ServerFailure && _limitCodes.contains(f.errorCode),
    noticeTick: state.noticeTick + 1,
  );

  Future<void> _onRewind(
    DiscoverRewindPressed e,
    Emitter<DiscoverState> emit,
  ) async {
    final res = await _rewind(const NoParams());
    res.match((f) => emit(_notice(f)), (profile) {
      if (profile == null) return;
      // Put them back on top of the deck.
      final profiles = [...state.profiles]..insert(state.index, profile);
      emit(state.copyWith(profiles: profiles));
    });
  }

  void _onRemoved(DiscoverProfileRemoved e, Emitter<DiscoverState> emit) {
    final i = state.profiles.indexWhere((p) => p.userId == e.userId);
    if (i < 0) return;
    final profiles = [...state.profiles]..removeAt(i);
    emit(
      state.copyWith(
        profiles: profiles,
        index: i < state.index ? state.index - 1 : state.index,
      ),
    );
  }

  Future<void> _onRequested(
    DiscoverRequested e,
    Emitter<DiscoverState> emit,
  ) async {
    emit(state.copyWith(status: DiscoverStatus.loading, city: () => e.city));

    final mine = await _getMyProfile(const NoParams());
    final Failure? profileFailure = mine.getLeft().toNullable();
    if (profileFailure != null) {
      emit(
        state.copyWith(
          status: DiscoverStatus.failure,
          failure: () => profileFailure,
        ),
      );
      return;
    }
    final me = mine.getOrElse((_) => null) ?? const MyProfile();
    if (!me.isComplete) {
      emit(_gate(me));
      return;
    }

    final res = await _getFeed(FeedParams(city: e.city));
    res.match(
      (f) => emit(
        // The server has the final say on who may discover.
        f.code == 403
            ? _gate(me)
            : state.copyWith(status: DiscoverStatus.failure, failure: () => f),
      ),
      (list) => emit(
        state.copyWith(
          status: DiscoverStatus.ready,
          profiles: list,
          index: 0,
          completion: me.completion,
          missing: const [],
        ),
      ),
    );
  }

  DiscoverState _gate(MyProfile me) => state.copyWith(
    status: DiscoverStatus.needsProfile,
    completion: me.completion,
    missing: me.missing,
    profiles: const [],
    index: 0,
  );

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
    res.match(
      (f) {
        if (f is ServerFailure && _limitCodes.contains(f.errorCode)) {
          // Not sent: bring the card back so they can pass or try tomorrow.
          emit(
            _notice(f).copyWith(index: state.index > 0 ? state.index - 1 : 0),
          );
        }
      },
      (r) {
        if (r.matched) {
          emit(
            state.copyWith(
              matchedProfile: () => current,
              matchedConversationId: () => r.conversationId,
              matchTick: state.matchTick + 1,
            ),
          );
        }
      },
    );
  }
}
