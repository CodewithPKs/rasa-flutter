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

  Future<void> _onRequested(ChatsRequested e, Emitter<ChatsState> emit) async {
    emit(state.copyWith(status: ChatsStatus.loading));
    final matchesRes = await _getMatches(const NoParams());
    final convosRes = await _getConversations(const NoParams());
    final likedRes = await _getLikedMe(const NoParams());
    final matches = matchesRes.getOrElse((_) => const []);
    final convos = convosRes.getOrElse((_) => const []);
    final liked = likedRes.getOrElse((_) => const []);
    if (matchesRes.isLeft() && convosRes.isLeft()) {
      emit(
        state.copyWith(
          status: ChatsStatus.failure,
          failure: () => matchesRes.getLeft().toNullable(),
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: ChatsStatus.ready,
        matches: matches,
        conversations: convos,
        likedMe: liked,
      ),
    );
  }
}
