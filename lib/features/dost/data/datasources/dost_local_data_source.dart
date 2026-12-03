import 'dart:convert';

import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/services/secure_storage/secure_storage.dart';

import '../models/dost_models.dart';

/// Dost on this phone: each chat in [SecureStorage] (encrypted, never sent
/// anywhere as a whole) and the "I've read what Dost is" flag in [PrefUtils].
abstract interface class DostLocalDataSource {
  /// The chat with [personaId], without anything older than [maxAge].
  Future<List<DostMessageModel>> loadChat(String personaId);

  /// Keeps the last [maxMessages] of [messages].
  Future<void> saveChat(String personaId, List<DostMessageModel> messages);

  Future<void> clearChat(String personaId);

  bool consent();

  Future<void> giveConsent();

  /// Deletes every Dost chat on this phone and the consent flag (sign-out).
  Future<void> clearAll();
}

class DostLocalDataSourceImpl implements DostLocalDataSource {
  DostLocalDataSourceImpl({
    required SecureStorage secureStorage,
    required PrefUtils prefs,
    DateTime Function()? now,
  }) : _secure = secureStorage,
       _prefs = prefs,
       _now = now ?? DateTime.now;

  final SecureStorage _secure;
  final PrefUtils _prefs;
  final DateTime Function() _now;

  /// How many turns of one chat stay on the phone.
  static const int maxMessages = 300;

  /// Turns older than this are deleted the next time the chat is opened.
  static const Duration maxAge = Duration(days: 7);

  static const String consentKey = 'dost.consent.v1';

  static String chatKey(String personaId) => 'dost.chat.$personaId';

  /// Persona ids that have had a chat on this phone, so [clearAll] finds
  /// every chat even if the server adds personas later.
  static const String chatIdsKey = 'dost.chat.ids';

  /// The personas the server has today, wiped on sign-out even if the
  /// index above is missing.
  static const List<String> knownPersonaIds = [
    'meera',
    'kabir',
    'maa',
    'aanya',
    'dost',
  ];

  Set<String> _chatIds() {
    final raw = _prefs.getString(key: chatIdsKey) ?? '';
    return raw.split(',').where((id) => id.isNotEmpty).toSet();
  }

  @override
  Future<List<DostMessageModel>> loadChat(String personaId) async {
    final saved = _decode(await _secure.read(chatKey(personaId)));
    final cutoff = _now().subtract(maxAge);
    final fresh = [
      for (final m in saved)
        if (!m.message.at.isBefore(cutoff)) m,
    ];
    final kept = _lastOnes(fresh);
    // Expired turns are deleted from the phone, not just hidden.
    if (kept.length != saved.length) await saveChat(personaId, kept);
    return kept;
  }

  @override
  Future<void> saveChat(
    String personaId,
    List<DostMessageModel> messages,
  ) async {
    final kept = _lastOnes(messages);
    if (kept.isEmpty) return _secure.delete(chatKey(personaId));
    await _secure.write(
      chatKey(personaId),
      jsonEncode([for (final m in kept) m.toJson()]),
    );
    final ids = _chatIds();
    if (ids.add(personaId)) {
      await _prefs.setString(key: chatIdsKey, value: ids.join(','));
    }
  }

  @override
  Future<void> clearAll() async {
    for (final id in {..._chatIds(), ...knownPersonaIds}) {
      await _secure.delete(chatKey(id));
    }
    await _prefs.remove(key: chatIdsKey);
    await _prefs.remove(key: consentKey);
  }

  @override
  Future<void> clearChat(String personaId) =>
      _secure.delete(chatKey(personaId));

  @override
  bool consent() => _prefs.getBool(key: consentKey) == true;

  @override
  Future<void> giveConsent() async {
    await _prefs.setBool(key: consentKey, value: true);
  }

  List<DostMessageModel> _lastOnes(List<DostMessageModel> all) =>
      all.length > maxMessages ? all.sublist(all.length - maxMessages) : all;

  /// A chat that can't be read (damaged or from an unknown version) is
  /// treated as empty rather than breaking the screen.
  List<DostMessageModel> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return [
        for (final item in list)
          if (item is Map<String, dynamic>) DostMessageModel.fromJson(item),
      ];
    } catch (_) {
      return const [];
    }
  }
}
