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
    on<ChatRefreshed>(_onRefreshed);
    on<ChatMessageSent>(_onSent);
  }

  final GetDatingMessages _getMessages;
  final SendDatingMessage _sendMessage;
  final MarkConversationRead _markRead;

  /// A load is on its way; a refresh due meanwhile is skipped.
  bool _loading = false;

  /// One list has loaded, so a message of mine it didn't have is a new one.
  bool _synced = false;

  int _lastLocalId = 0;

  /// Messages the server accepted that no loaded list has shown yet. A list
  /// asked for before the send finished doesn't have them; they must stay.
  final Set<String> _acceptedIds = {};

  Future<void> _onOpened(ChatOpened e, Emitter<ChatState> emit) async {
    _loading = true;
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
    _loading = false;
    res.match(
      (f) => emit(state.copyWith(status: ChatStatus.failure, failure: () => f)),
      (msgs) => emit(
        state.copyWith(status: ChatStatus.ready, messages: _merge(msgs)),
      ),
    );
    await _markRead(e.conversationId);
  }

  /// The quiet refresh while the chat is open: a failure changes nothing and
  /// the next one tries again.
  Future<void> _onRefreshed(ChatRefreshed e, Emitter<ChatState> emit) async {
    final id = state.conversationId;
    if (_loading || id.isEmpty) return;
    _loading = true;
    final res = await _getMessages(
      MessagesParams(conversationId: id, myUserId: state.myUserId),
    );
    _loading = false;
    if (isClosed) return;
    final loaded = res.toNullable();
    if (loaded == null) return;

    final known = {for (final m in state.messages) m.id};
    final theyWrote = loaded.any((m) => !m.fromMe && !known.contains(m.id));
    final next = state.copyWith(
      status: ChatStatus.ready,
      messages: _merge(loaded),
    );
    if (next != state) emit(next);
    if (theyWrote) await _markRead(id);
  }

  /// [loaded] (the newest page, oldest first) laid over what is on screen:
  /// older messages that slid out of the page stay, and so do my messages
  /// the server has not listed yet, after everything else.
  List<DatingMessage> _merge(List<DatingMessage> loaded) {
    final shown = state.messages;
    final shownIds = {for (final m in shown) m.id};
    final loadedIds = {for (final m in loaded) m.id};
    _acceptedIds.removeAll(loadedIds);

    final overlap = loaded.isEmpty
        ? -1
        : shown.indexWhere((m) => m.id == loaded.first.id);
    final older = overlap > 0
        ? shown
              .sublist(0, overlap)
              .where((m) => !m.isLocal && !_acceptedIds.contains(m.id))
        : const <DatingMessage>[];

    // A message still being sent may already be in the server's list: it is
    // the one of mine, new here, with the same text.
    final arrived = [
      for (final m in loaded)
        if (_synced && m.fromMe && !shownIds.contains(m.id)) m.text,
    ];
    _synced = true;
    final waiting = [
      for (final m in shown)
        if (m.isLocal
            ? !arrived.remove(m.text)
            : _acceptedIds.contains(m.id) && !loadedIds.contains(m.id))
          m,
    ];
    return [...older, ...loaded, ...waiting];
  }

  Future<void> _onSent(ChatMessageSent e, Emitter<ChatState> emit) async {
    final text = e.text.trim();
    if (text.isEmpty || state.conversationId.isEmpty) return;
    // Optimistic append.
    final optimistic = DatingMessage(
      id: '$_localPrefix${++_lastLocalId}',
      fromMe: true,
      text: text,
    );
    emit(
      state.copyWith(messages: [...state.messages, optimistic], sending: true),
    );
    final res = await _sendMessage(
      SendParams(conversationId: state.conversationId, text: text),
    );

    final onScreen = state.messages.any((m) => m.id == optimistic.id);
    final stillSending = state.messages.any(
      (m) => m.isLocal && m.id != optimistic.id,
    );
    res.match(
      (f) {
        // A refresh already brought it back from the server: it did go.
        if (!onScreen) return emit(state.copyWith(sending: stillSending));
        // Not sent: take the bubble back off so it doesn't look delivered.
        emit(
          state.copyWith(
            sending: stillSending,
            messages: _without(optimistic.id),
            failure: () => f,
            failTick: state.failTick + 1,
          ),
        );
      },
      (sent) {
        // Without an id of its own it stays as it is until a list has it.
        if (sent.id.isEmpty) {
          return emit(state.copyWith(sending: stillSending));
        }
        final listed = state.messages.any((m) => m.id == sent.id);
        if (!listed) _acceptedIds.add(sent.id);
        emit(
          state.copyWith(
            sending: stillSending,
            messages: listed
                ? _without(optimistic.id)
                : onScreen
                ? [
                    for (final m in state.messages)
                      m.id == optimistic.id ? sent : m,
                  ]
                : [...state.messages, sent],
          ),
        );
      },
    );
  }

  List<DatingMessage> _without(String id) => [
    for (final m in state.messages)
      if (m.id != id) m,
  ];
}
