import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/dating_entities.dart';
import '../../domain/usecases/dating_usecases.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({
    required GetDatingMessages getMessages,
    required SendDatingMessage sendMessage,
    required MarkConversationRead markRead,
  }) : _getMessages = getMessages,
       _sendMessage = sendMessage,
       _markRead = markRead,
       super(const ChatState()) {
    on<ChatOpened>(_onOpened);
    on<ChatMessageSent>(_onSent);
  }

  final GetDatingMessages _getMessages;
  final SendDatingMessage _sendMessage;
  final MarkConversationRead _markRead;

  Future<void> _onOpened(ChatOpened e, Emitter<ChatState> emit) async {
    emit(
      state.copyWith(
        status: ChatStatus.loading,
        conversationId: e.conversationId,
        myUserId: e.myUserId,
      ),
    );
    final res = await _getMessages(
      MessagesParams(conversationId: e.conversationId, myUserId: e.myUserId),
    );
    res.match(
      (f) => emit(state.copyWith(status: ChatStatus.failure, failure: () => f)),
      (msgs) => emit(state.copyWith(status: ChatStatus.ready, messages: msgs)),
    );
    await _markRead(e.conversationId);
  }

  Future<void> _onSent(ChatMessageSent e, Emitter<ChatState> emit) async {
    final text = e.text.trim();
    if (text.isEmpty || state.conversationId.isEmpty) return;
    // Optimistic append.
    final optimistic = DatingMessage(
      id: 'local-${state.messages.length}',
      fromMe: true,
      text: text,
    );
    emit(
      state.copyWith(messages: [...state.messages, optimistic], sending: true),
    );
    final res = await _sendMessage(
      SendParams(conversationId: state.conversationId, text: text),
    );
    res.match(
      // Not sent: take the bubble back off so it doesn't look delivered.
      (f) => emit(
        state.copyWith(
          sending: false,
          messages: [
            for (final m in state.messages)
              if (m.id != optimistic.id) m,
          ],
          failure: () => f,
          failTick: state.failTick + 1,
        ),
      ),
      (_) => emit(state.copyWith(sending: false)),
    );
  }
}
