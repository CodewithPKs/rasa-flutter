part of 'dost_chat_bloc.dart';

sealed class DostChatEvent {
  const DostChatEvent();
}

/// The chat with [persona] opened; [plus] decides the limit banner's words.
class DostChatOpened extends DostChatEvent {
  const DostChatOpened(this.persona, {this.plus = false});
  final DostPersona persona;
  final bool plus;
}

class DostMessageSent extends DostChatEvent {
  const DostMessageSent(this.text);
  final String text;
}

/// The reply at [index] of the chat was reported.
class DostReplyReported extends DostChatEvent {
  const DostReplyReported(this.index);
  final int index;
}

/// The person confirmed "Chat clear karo".
class DostChatCleared extends DostChatEvent {
  const DostChatCleared();
}

/// A helpline button: opens the dialer with [number].
class DostHelplineCalled extends DostChatEvent {
  const DostHelplineCalled(this.number);
  final String number;
}
