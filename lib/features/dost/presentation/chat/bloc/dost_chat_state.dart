part of 'dost_chat_bloc.dart';

enum DostChatStatus { initial, loading, ready }

/// Why nothing more can be sent from this chat right now.
enum DostChatLock {
  none,

  /// Today's messages are used up (DOST_LIMIT).
  limit,

  /// Dost was switched off (DOST_OFF).
  off,
}

/// A one-shot outcome for a SnackBar.
enum DostChatNotice { none, failed, reported, reportFailed, callFailed }

class DostChatState extends Equatable {
  const DostChatState({
    this.status = DostChatStatus.initial,
    this.persona = const DostPersona(id: '', name: 'Dost'),
    this.plus = false,
    this.messages = const [],
    this.sending = false,
    this.hiddenBubbles = 0,
    this.lock = DostChatLock.none,
    this.lockFailure,
    this.returnedText = '',
    this.returnedTick = 0,
    this.notice = DostChatNotice.none,
    this.noticeFailure,
    this.calledNumber = '',
    this.noticeTick = 0,
  });

  final DostChatStatus status;
  final DostPersona persona;

  /// Rasa Plus: the limit banner then doesn't offer Plus.
  final bool plus;

  /// The saved chat, oldest first. The greeting is not in it.
  final List<DostMessage> messages;

  /// Waiting for the server's reply.
  final bool sending;

  /// Bubbles of the last reply still to be revealed.
  final int hiddenBubbles;

  final DostChatLock lock;

  /// Why [lock] happened; the banner turns it into words (the server's, or
  /// the app's own when it sent none).
  final Failure? lockFailure;

  /// One-shot: a message that did not go, back into the input;
  /// [returnedTick] changes every time.
  final String returnedText;
  final int returnedTick;

  /// One-shot outcome; [noticeTick] changes every time.
  final DostChatNotice notice;
  final Failure? noticeFailure;

  /// The helpline the dialer could not be opened for.
  final String calledNumber;
  final int noticeTick;

  /// "Meera typing…": waiting for the server, or more bubbles to come.
  bool get typing => sending || hiddenBubbles > 0;

  bool get locked => lock != DostChatLock.none;

  bool get canSend => status == DostChatStatus.ready && !typing && !locked;

  DostChatState copyWith({
    DostChatStatus? status,
    List<DostMessage>? messages,
    bool? sending,
    int? hiddenBubbles,
    DostChatLock? lock,
    Failure? Function()? lockFailure,
    String? returnedText,
    int? returnedTick,
    DostChatNotice? notice,
    Failure? Function()? noticeFailure,
    String? calledNumber,
    int? noticeTick,
  }) {
    return DostChatState(
      status: status ?? this.status,
      persona: persona,
      plus: plus,
      messages: messages ?? this.messages,
      sending: sending ?? this.sending,
      hiddenBubbles: hiddenBubbles ?? this.hiddenBubbles,
      lock: lock ?? this.lock,
      lockFailure: lockFailure != null ? lockFailure() : this.lockFailure,
      returnedText: returnedText ?? this.returnedText,
      returnedTick: returnedTick ?? this.returnedTick,
      notice: notice ?? this.notice,
      noticeFailure: noticeFailure != null
          ? noticeFailure()
          : this.noticeFailure,
      calledNumber: calledNumber ?? this.calledNumber,
      noticeTick: noticeTick ?? this.noticeTick,
    );
  }

  @override
  List<Object?> get props => [
    status,
    persona,
    plus,
    messages,
    sending,
    hiddenBubbles,
    lock,
    lockFailure,
    returnedText,
    returnedTick,
    notice,
    noticeFailure,
    calledNumber,
    noticeTick,
  ];
}
