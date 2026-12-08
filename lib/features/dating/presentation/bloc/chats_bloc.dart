import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../domain/entities/dating_entities.dart';
import '../../domain/usecases/dating_usecases.dart';

part 'chats_event.dart';
part 'chats_state.dart';

class ChatsBloc extends Bloc<ChatsEvent, ChatsState> {
  ChatsBloc({
    required GetDatingMatches getMatches,
    required GetDatingConversations getConversations,
    required GetLikedMe getLikedMe,
    required SwipeProfile swipe,
  }) : _getMatches = getMatches,
       _getConversations = getConversations,
       _getLikedMe = getLikedMe,
       _swipe = swipe,
       super(const ChatsState()) {
    on<ChatsRequested>(_onRequested);
    on<LikeBackPressed>(_onLikeBack);
    on<LikerPassed>(_onPass);
  }

  final GetDatingMatches _getMatches;
  final GetDatingConversations _getConversations;
  final GetLikedMe _getLikedMe;
  final SwipeProfile _swipe;

  List<DiscoverProfile> _without(String userId) =>
      state.likedMe.where((p) => p.userId != userId).toList();

  /// Like them back from "Likes you" — that makes a match at once.
  Future<void> _onLikeBack(LikeBackPressed e, Emitter<ChatsState> emit) async {
    final res = await _swipe(
      SwipeParams(toUser: e.profile.userId, type: 'like'),
    );
    await res.match(
      (f) async => emit(
        state.copyWith(failure: () => f, noticeTick: state.noticeTick + 1),
      ),
      (r) async {
        emit(
          state.copyWith(
            likedMe: _without(e.profile.userId),
            openChat: () => r.matched && r.conversationId != null
                ? MatchSummary(
                    id: '',
                    conversationId: r.conversationId,
                    name: e.profile.name,
                    photo: e.profile.firstPhoto,
                    otherUserId: e.profile.userId,
                  )
                : null,
            openChatTick: state.openChatTick + 1,
          ),
        );
        // The new match shows up in the list behind the chat.
        final matches = await _getMatches(const NoParams());
        matches.match((_) {}, (m) => emit(state.copyWith(matches: m)));
      },
    );
  }

  Future<void> _onPass(LikerPassed e, Emitter<ChatsState> emit) async {
    emit(state.copyWith(likedMe: _without(e.userId)));
    await _swipe(SwipeParams(toUser: e.userId, type: 'pass'));
  }

  /// The first load shows as loading; later ones keep the list on screen,
  /// and a failed one leaves it as it was.
  Future<void> _onRequested(ChatsRequested e, Emitter<ChatsState> emit) async {
    if (state.refreshing) return;
    final first = state.status != ChatsStatus.ready;
    emit(
      state.copyWith(
        status: first ? ChatsStatus.loading : null,
        refreshing: true,
      ),
    );
    final matchesRes = await _getMatches(const NoParams());
    final convosRes = await _getConversations(const NoParams());
    final likedRes = await _getLikedMe(const NoParams());
    if (matchesRes.isLeft() && convosRes.isLeft()) {
      emit(
        state.copyWith(
          status: first ? ChatsStatus.failure : null,
          failure: () => matchesRes.getLeft().toNullable(),
          noticeTick: first || e.quiet ? null : state.noticeTick + 1,
          refreshing: false,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: ChatsStatus.ready,
        matches: matchesRes.getOrElse((_) => state.matches),
        conversations: convosRes.getOrElse((_) => state.conversations),
        likedMe: likedRes.getOrElse((_) => state.likedMe),
        refreshing: false,
      ),
    );
  }
}
