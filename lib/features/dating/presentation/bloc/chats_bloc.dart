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
  }) : _getMatches = getMatches,
       _getConversations = getConversations,
       super(const ChatsState()) {
    on<ChatsRequested>(_onRequested);
  }

  final GetDatingMatches _getMatches;
  final GetDatingConversations _getConversations;

  Future<void> _onRequested(ChatsRequested e, Emitter<ChatsState> emit) async {
    emit(state.copyWith(status: ChatsStatus.loading));
    final matchesRes = await _getMatches(const NoParams());
    final convosRes = await _getConversations(const NoParams());
    final matches = matchesRes.getOrElse((_) => const []);
    final convos = convosRes.getOrElse((_) => const []);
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
      ),
    );
  }
}
