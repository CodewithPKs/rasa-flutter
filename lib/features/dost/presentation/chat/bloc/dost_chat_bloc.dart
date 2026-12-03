import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/services/external_actions.dart';

import '../../../domain/entities/dost_entities.dart';
import '../../../domain/failures/dost_failures.dart';
import '../../../domain/usecases/dost_usecases.dart';
import '../../../domain/utils/dost_chat_rules.dart';

part 'dost_chat_event.dart';
part 'dost_chat_state.dart';

/// One chat with one persona. Turns are kept on the phone; each message goes
/// to the server with the recent turns, and the reply shows bubble by bubble
/// with a typing pause, like a person texting.
class DostChatBloc extends Bloc<DostChatEvent, DostChatState> {
  DostChatBloc({
    required LoadDostChat loadChat,
    required SaveDostChat saveChat,
    required ClearDostChat clearChat,
    required SendDostMessage sendMessage,
    required ReportDostReply reportReply,
    required ExternalActions actions,
    Future<void> Function(Duration pause)? wait,
  }) : _load = loadChat,
       _save = saveChat,
       _clear = clearChat,
       _send = sendMessage,
       _report = reportReply,
       _actions = actions,
       _wait = wait ?? _delay,
       super(const DostChatState()) {
    on<DostChatOpened>(_onOpened);
    on<DostMessageSent>(_onSent);
    on<DostReplyReported>(_onReported);
    on<DostChatCleared>(_onCleared);
    on<DostHelplineCalled>(_onHelplineCalled);
  }

  final LoadDostChat _load;
  final SaveDostChat _save;
  final ClearDostChat _clear;
  final SendDostMessage _send;
  final ReportDostReply _report;
  final ExternalActions _actions;

  /// The typing pause before each bubble (instant in tests).
  final Future<void> Function(Duration pause) _wait;

  static Future<void> _delay(Duration pause) => Future<void>.delayed(pause);

  Future<void> _onOpened(DostChatOpened e, Emitter<DostChatState> emit) async {
    emit(
      DostChatState(
        status: DostChatStatus.loading,
        persona: e.persona,
        plus: e.plus,
      ),
    );
    final saved = await _load(DostChatParams(e.persona.id));
    emit(
      state.copyWith(
        status: DostChatStatus.ready,
        messages: saved.getOrElse((_) => const []),
      ),
    );
  }

  Future<void> _onSent(DostMessageSent e, Emitter<DostChatState> emit) async {
    final text = e.text.trim();
    if (text.isEmpty || !state.canSend) return;
    final history = state.messages;
    final mine = DostMessage(
      role: DostRole.user,
      text: text,
      at: DateTime.now(),
    );
    emit(state.copyWith(messages: [...history, mine], sending: true));
    final waited = Stopwatch()..start();

    final res = await _send(
      SendDostMessageParams(
        personaId: state.persona.id,
        history: history,
        text: text,
      ),
    );
    final reply = res.toNullable();
    if (reply == null || reply.reply.trim().isEmpty) {
      emit(_unsent(res.getLeft().toNullable() ?? DostBusyFailure(), mine));
      return;
    }

    final theirs = DostMessage(
      role: DostRole.assistant,
      text: reply.reply,
      sig: reply.sig.isEmpty ? null : reply.sig,
      at: DateTime.now(),
      crisis: reply.crisis,
    );
    final all = [...history, mine, theirs];
    // Saved before the reveal, so leaving mid-way never loses the reply.
    await _save(SaveDostChatParams(state.persona.id, all));
    final bubbles = theirs.bubbles;
    emit(
      state.copyWith(
        messages: all,
        sending: false,
        hiddenBubbles: bubbles.length,
      ),
    );
    for (var i = 0; i < bubbles.length; i++) {
      var pause = dostTypingPause(bubbles[i]);
      // The wait for the server already looked like typing.
      if (i == 0) pause -= waited.elapsed;
      if (pause > Duration.zero) await _wait(pause);
      if (isClosed || !identical(state.messages.lastOrNull, theirs)) return;
      emit(state.copyWith(hiddenBubbles: bubbles.length - i - 1));
    }
  }

  /// The message did not go: take it off the chat and hand the text back to
  /// the input, then say why (a banner when no more can be sent today).
  DostChatState _unsent(Failure f, DostMessage mine) {
    final next = state.copyWith(
      messages: [
        for (final m in state.messages)
          if (!identical(m, mine)) m,
      ],
      sending: false,
      returnedText: mine.text,
      returnedTick: state.returnedTick + 1,
    );
    return switch (f) {
      DostLimitFailure() => next.copyWith(
        lock: DostChatLock.limit,
        lockMessage: f.message,
      ),
      DostOffFailure() => next.copyWith(
        lock: DostChatLock.off,
        lockMessage: f.message,
      ),
      _ => next.copyWith(
        notice: DostChatNotice.failed,
        noticeFailure: () => f,
        noticeTick: state.noticeTick + 1,
      ),
    };
  }

  Future<void> _onReported(
    DostReplyReported e,
    Emitter<DostChatState> emit,
  ) async {
    final messages = state.messages;
    if (e.index < 0 ||
        e.index >= messages.length ||
        messages[e.index].fromUser) {
      return;
    }
    final res = await _report(
      ReportDostReplyParams(
        personaId: state.persona.id,
        history: messages,
        index: e.index,
      ),
    );
    emit(
      res.match(
        (f) => state.copyWith(
          notice: DostChatNotice.reportFailed,
          noticeFailure: () => f,
          noticeTick: state.noticeTick + 1,
        ),
        (_) => state.copyWith(
          notice: DostChatNotice.reported,
          noticeFailure: () => null,
          noticeTick: state.noticeTick + 1,
        ),
      ),
    );
  }

  Future<void> _onCleared(
    DostChatCleared e,
    Emitter<DostChatState> emit,
  ) async {
    if (state.status != DostChatStatus.ready || state.typing) return;
    emit(state.copyWith(messages: const []));
    await _clear(DostChatParams(state.persona.id));
  }

  Future<void> _onHelplineCalled(
    DostHelplineCalled e,
    Emitter<DostChatState> emit,
  ) async {
    final opened = await _actions.call(e.number);
    if (opened) return;
    emit(
      state.copyWith(
        notice: DostChatNotice.callFailed,
        calledNumber: e.number,
        noticeTick: state.noticeTick + 1,
      ),
    );
  }
}
