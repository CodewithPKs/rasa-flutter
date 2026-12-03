import 'package:equatable/equatable.dart';

import '../utils/dost_chat_rules.dart';

/// Who wrote a chat turn.
enum DostRole { user, assistant }

/// One of the AI companions someone can talk to.
class DostPersona extends Equatable {
  const DostPersona({
    required this.id,
    required this.name,
    this.vibe = '',
    this.greeting = '',
    this.romantic = false,
  });

  final String id;
  final String name;

  /// A two-word feel, e.g. "didi vibe".
  final String vibe;

  /// The persona's first message. Shown locally, never sent to the server.
  final String greeting;

  /// A romantic companion (sweet, never sexual).
  final bool romantic;

  @override
  List<Object?> get props => [id, name, vibe, greeting, romantic];
}

/// Today's messages: how many were used and how many are allowed.
class DostLimit extends Equatable {
  const DostLimit({this.used = 0, this.max = 0});

  final int used;
  final int max;

  @override
  List<Object?> get props => [used, max];
}

/// Whether Dost is on, who to talk to, and today's count (GET /dost).
class DostStatus extends Equatable {
  const DostStatus({
    this.enabled = false,
    this.personas = const [],
    this.limit = const DostLimit(),
    this.plus = false,
  });

  final bool enabled;

  /// In the order the server lists them.
  final List<DostPersona> personas;
  final DostLimit limit;

  /// Rasa Plus members get more messages a day.
  final bool plus;

  @override
  List<Object?> get props => [enabled, personas, limit, plus];
}

/// The server's safety check of the latest message.
class DostSafety extends Equatable {
  const DostSafety({this.category = 'none', this.crisis = false});

  final String category;

  /// The person may be in danger right now: show the helplines.
  final bool crisis;

  @override
  List<Object?> get props => [category, crisis];
}

/// Dost's answer to one message.
class DostReply extends Equatable {
  const DostReply({
    required this.reply,
    this.bubbles = const [],
    this.sig = '',
    this.safety,
    this.limit = const DostLimit(),
  });

  /// The whole reply, exactly as received: it is sent back later with [sig].
  final String reply;
  final List<String> bubbles;

  /// The server's signature of [reply].
  final String sig;
  final DostSafety? safety;
  final DostLimit limit;

  bool get crisis => safety?.crisis ?? false;

  @override
  List<Object?> get props => [reply, bubbles, sig, safety, limit];
}

/// One turn of a chat, as kept on the phone.
class DostMessage extends Equatable {
  const DostMessage({
    required this.role,
    required this.text,
    required this.at,
    this.sig,
    this.crisis = false,
  });

  final DostRole role;

  /// For a reply, exactly what the server sent (its [sig] covers it).
  final String text;
  final DateTime at;

  /// Replies only: the server's signature, sent back with the text.
  final String? sig;

  /// The reply came with a crisis flag: the helplines card stays under it.
  final bool crisis;

  bool get fromUser => role == DostRole.user;

  /// What the chat shows: a reply splits into up to three bubbles.
  List<String> get bubbles => fromUser ? [text] : dostBubbles(text);

  @override
  List<Object?> get props => [role, text, at, sig, crisis];
}
