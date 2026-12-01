import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../../domain/entities/dating_entities.dart';

abstract interface class DatingRemoteDataSource {
  Future<List<DiscoverProfile>> feed({String? city});
  Future<MatchResult> swipe({required String toUser, required String type});
  Future<List<MatchSummary>> matches();
  Future<List<DatingConversation>> conversations();
  Future<List<DatingMessage>> messages(String conversationId, String myUserId);
  Future<DatingMessage> sendMessage(String conversationId, String text);
  Future<void> markRead(String conversationId);
  Future<List<DiscoverProfile>> likedMe();
  Future<DiscoverProfile?> rewind();
  Future<SwipeLimits> limits();
}

class DatingRemoteDataSourceImpl implements DatingRemoteDataSource {
  DatingRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  Map<String, dynamic> _m(Object? v) =>
      v is Map<String, dynamic> ? v : const {};
  List<dynamic> _items(dynamic data) => data is Map<String, dynamic>
      ? (data['items'] as List<dynamic>? ?? const [])
      : const [];

  dynamic _unwrap(Object? res) {
    if (res is SuccessResponse) return res.data;
    if (res is ErrorResponse) throw serverExceptionFrom(res);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  Future<Object?> _get(
    String e, [
    Map<String, dynamic>? q,
    Map<String, dynamic>? p,
  ]) async {
    try {
      return await _net.getAPICall(
        endpoint: e,
        queryParameters: q,
        pathParameters: p,
      );
    } on AppException catch (x) {
      throw ConnectionException(x.toString());
    }
  }

  Future<Object?> _post(
    String e,
    Map<String, dynamic> data, [
    Map<String, dynamic>? p,
  ]) async {
    try {
      return await _net.postAPICall(endpoint: e, data: data, pathParameters: p);
    } on AppException catch (x) {
      throw ConnectionException(x.toString());
    }
  }

  List<String> _photoUrls(dynamic photos) {
    final list = (photos as List<dynamic>? ?? const []);
    return list
        .map((p) {
          if (p is Map) return (p['url'] ?? '').toString();
          return p.toString();
        })
        .where((u) => u.isNotEmpty)
        .toList();
  }

  DiscoverProfile _profile(Map<String, dynamic> j) => DiscoverProfile(
    userId: (j['userId'] ?? j['user'] ?? j['_id'] ?? '').toString(),
    name: (j['name'] ?? '').toString(),
    verified: j['photoVerification'] == 'verified',
    superLike: j['superLike'] == true,
    age: (j['age'] as num?)?.toInt(),
    job: (j['job'] ?? '').toString(),
    bio: (j['bio'] ?? '').toString(),
    photos: _photoUrls(j['photos']),
    interests: (j['interests'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(),
    prompts: (j['prompts'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (p) => ProfilePrompt(
            question: (p['question'] ?? '').toString(),
            answer: (p['answer'] ?? '').toString(),
          ),
        )
        .toList(),
  );

  @override
  Future<List<DiscoverProfile>> feed({String? city}) async {
    final data = _unwrap(
      await _get('/dating/feed', {
        'limit': 30,
        if (city != null && city.isNotEmpty) 'city': city,
      }),
    );
    return _items(
      data,
    ).whereType<Map<String, dynamic>>().map(_profile).toList();
  }

  @override
  Future<MatchResult> swipe({
    required String toUser,
    required String type,
  }) async {
    final data = _m(
      _unwrap(await _post('/dating/swipe', {'toUser': toUser, 'type': type})),
    );
    final match = _m(data['match']);
    return MatchResult(
      matched: data['matched'] == true,
      conversationId: match['conversationId']?.toString(),
    );
  }

  @override
  Future<List<MatchSummary>> matches() async {
    final data = _unwrap(await _get('/dating/matches'));
    return _items(data).whereType<Map<String, dynamic>>().map((j) {
      final p = _m(j['profile']);
      return MatchSummary(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        conversationId: j['conversationId']?.toString(),
        name: (p['name'] ?? 'Match').toString(),
        otherUserId: (p['userId'] ?? '').toString(),
        photo: _photoUrls(p['photos']).isEmpty
            ? null
            : _photoUrls(p['photos']).first,
      );
    }).toList();
  }

  @override
  Future<List<DatingConversation>> conversations() async {
    final data = _unwrap(await _get('/chat/conversations'));
    return _items(data).whereType<Map<String, dynamic>>().map((j) {
      final last = _m(j['lastMessage']);
      return DatingConversation(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        lastText: (last['text'] ?? '').toString(),
        unread: (j['unread'] as num? ?? 0).toInt(),
      );
    }).toList();
  }

  @override
  Future<List<DatingMessage>> messages(
    String conversationId,
    String myUserId,
  ) async {
    final data = _unwrap(
      await _get(
        '/chat/conversations/{id}/messages',
        {'limit': 50},
        {'id': conversationId},
      ),
    );
    final msgs = _items(data)
        .whereType<Map<String, dynamic>>()
        .map(
          (j) => DatingMessage(
            id: (j['_id'] ?? j['id'] ?? '').toString(),
            fromMe: (j['sender'] ?? '').toString() == myUserId,
            text: (j['text'] ?? '').toString(),
          ),
        )
        .toList();
    return msgs.reversed.toList(); // API returns newest-first
  }

  @override
  Future<DatingMessage> sendMessage(String conversationId, String text) async {
    final data = _m(
      _unwrap(
        await _post('/chat/messages', {
          'conversationId': conversationId,
          'text': text,
        }),
      ),
    );
    return DatingMessage(
      id: (data['_id'] ?? data['id'] ?? '').toString(),
      fromMe: true,
      text: text,
    );
  }

  @override
  Future<void> markRead(String conversationId) async {
    await _post('/chat/conversations/{id}/read', const {}, {
      'id': conversationId,
    });
  }

  @override
  Future<List<DiscoverProfile>> likedMe() async {
    final data = _unwrap(await _get(Endpoints.datingLikedMe, {'limit': 50}));
    return _items(
      data,
    ).whereType<Map<String, dynamic>>().map(_profile).toList();
  }

  @override
  Future<DiscoverProfile?> rewind() async {
    final data = _m(_unwrap(await _post(Endpoints.datingRewind, const {})));
    final p = data['profile'];
    return p is Map<String, dynamic> ? _profile(p) : null;
  }

  @override
  Future<SwipeLimits> limits() async {
    final data = _m(_unwrap(await _get(Endpoints.datingLimits)));
    return SwipeLimits(
      plus: data['plus'] == true,
      likesLeft: (data['likesLeft'] as num?)?.toInt(),
      superLikesLeft: (data['superLikesLeft'] as num? ?? 0).toInt(),
    );
  }
}
