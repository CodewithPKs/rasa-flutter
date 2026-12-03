import '../../domain/entities/dost_entities.dart';
import '../../domain/utils/dost_chat_rules.dart';

String _s(Object? v) => v?.toString() ?? '';
int _i(Object? v) => (v as num?)?.toInt() ?? 0;
Map<String, dynamic> _m(Object? v) => v is Map<String, dynamic> ? v : const {};

/// How many recent turns go with each message.
const int kDostContextTurns = 24;

class DostPersonaModel {
  const DostPersonaModel(this.persona);
  final DostPersona persona;

  factory DostPersonaModel.fromJson(Map<String, dynamic> j) => DostPersonaModel(
    DostPersona(
      id: _s(j['id']),
      name: _s(j['name']),
      vibe: _s(j['vibe']),
      greeting: _s(j['greeting']),
      romantic: j['romantic'] == true,
    ),
  );

  Map<String, dynamic> toJson() => {
    'id': persona.id,
    'name': persona.name,
    'vibe': persona.vibe,
    'greeting': persona.greeting,
    'romantic': persona.romantic,
  };

  factory DostPersonaModel.fromEntity(DostPersona e) => DostPersonaModel(e);
  DostPersona toEntity() => persona;
}

class DostLimitModel {
  const DostLimitModel(this.limit);
  final DostLimit limit;

  factory DostLimitModel.fromJson(Map<String, dynamic> j) =>
      DostLimitModel(DostLimit(used: _i(j['used']), max: _i(j['max'])));

  Map<String, dynamic> toJson() => {'used': limit.used, 'max': limit.max};

  factory DostLimitModel.fromEntity(DostLimit e) => DostLimitModel(e);
  DostLimit toEntity() => limit;
}

/// GET /dost.
class DostStatusModel {
  const DostStatusModel(this.status);
  final DostStatus status;

  factory DostStatusModel.fromJson(Map<String, dynamic> j) => DostStatusModel(
    DostStatus(
      enabled: j['enabled'] == true,
      personas: [
        for (final p in (j['personas'] as List<dynamic>? ?? const []))
          if (p is Map<String, dynamic>)
            DostPersonaModel.fromJson(p).toEntity(),
      ],
      limit: DostLimitModel.fromJson(_m(j['limit'])).toEntity(),
      plus: j['plus'] == true,
    ),
  );

  Map<String, dynamic> toJson() => {
    'enabled': status.enabled,
    'personas': [for (final p in status.personas) DostPersonaModel(p).toJson()],
    'limit': DostLimitModel(status.limit).toJson(),
    'plus': status.plus,
  };

  factory DostStatusModel.fromEntity(DostStatus e) => DostStatusModel(e);
  DostStatus toEntity() => status;
}

class DostSafetyModel {
  const DostSafetyModel(this.safety);
  final DostSafety safety;

  factory DostSafetyModel.fromJson(Map<String, dynamic> j) => DostSafetyModel(
    DostSafety(
      category: j['category'] == null ? 'none' : _s(j['category']),
      crisis: j['crisis'] == true,
    ),
  );

  Map<String, dynamic> toJson() => {
    'category': safety.category,
    'crisis': safety.crisis,
  };

  factory DostSafetyModel.fromEntity(DostSafety e) => DostSafetyModel(e);
  DostSafety toEntity() => safety;
}

/// POST /dost/chat's answer.
class DostReplyModel {
  const DostReplyModel(this.reply);
  final DostReply reply;

  factory DostReplyModel.fromJson(Map<String, dynamic> j) {
    final safety = j['safety'];
    return DostReplyModel(
      DostReply(
        // Kept exactly as sent: the signature covers these characters.
        reply: _s(j['reply']),
        bubbles: [
          for (final b in (j['bubbles'] as List<dynamic>? ?? const []))
            b.toString(),
        ],
        sig: _s(j['sig']),
        safety: safety is Map<String, dynamic>
            ? DostSafetyModel.fromJson(safety).toEntity()
            : null,
        limit: DostLimitModel.fromJson(_m(j['limit'])).toEntity(),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'reply': reply.reply,
    'bubbles': reply.bubbles,
    'sig': reply.sig,
    'safety': reply.safety == null
        ? null
        : DostSafetyModel(reply.safety!).toJson(),
    'limit': DostLimitModel(reply.limit).toJson(),
  };

  factory DostReplyModel.fromEntity(DostReply e) => DostReplyModel(e);
  DostReply toEntity() => reply;
}

/// A chat turn as kept on the phone:
/// `{ role, text, sig?, at (ISO), crisis? }`.
class DostMessageModel {
  const DostMessageModel(this.message);
  final DostMessage message;

  factory DostMessageModel.fromJson(Map<String, dynamic> j) {
    final sig = j['sig'];
    return DostMessageModel(
      DostMessage(
        role: j['role'] == 'assistant' ? DostRole.assistant : DostRole.user,
        text: _s(j['text']),
        // An unreadable time counts as long ago, so it expires.
        at:
            DateTime.tryParse(_s(j['at'])) ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        sig: sig is String && sig.isNotEmpty ? sig : null,
        crisis: j['crisis'] == true,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'role': message.role.name,
    'text': message.text,
    if (message.sig != null) 'sig': message.sig,
    'at': message.at.toUtc().toIso8601String(),
    if (message.crisis) 'crisis': true,
  };

  factory DostMessageModel.fromEntity(DostMessage e) => DostMessageModel(e);
  DostMessage toEntity() => message;
}

/// POST /dost/chat: the last [kDostContextTurns] turns, ending with the new
/// message. Replies go back with their signature exactly as received (the
/// server drops any it did not sign); the greeting is never stored, so it is
/// never sent. A turn longer than the server accepts is left out.
Map<String, dynamic> dostChatBody(
  String personaId,
  List<DostMessage> history,
  String text,
) {
  final turns = <Map<String, dynamic>>[
    for (final m in history)
      if (m.text.isNotEmpty && m.text.length <= kDostMaxTextChars)
        {
          'role': m.role.name,
          'text': m.text,
          if (!m.fromUser && m.sig != null) 'sig': m.sig,
        },
    {'role': DostRole.user.name, 'text': text},
  ];
  return {
    'persona': personaId,
    'messages': turns.length > kDostContextTurns
        ? turns.sublist(turns.length - kDostContextTurns)
        : turns,
  };
}

/// POST /dost/report: the turns (no signatures) and an optional reason.
Map<String, dynamic> dostReportBody(
  String personaId,
  List<DostMessage> turns, {
  String? reason,
}) => {
  'persona': personaId,
  'messages': [
    for (final m in turns)
      {
        'role': m.role.name,
        'text': m.text.length > kDostMaxTextChars
            ? m.text.substring(0, kDostMaxTextChars)
            : m.text,
      },
  ],
  if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
};
