import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../../domain/entities/my_profile.dart';

abstract interface class MyProfileRemoteDataSource {
  Future<MyProfile?> mine();
  Future<MyProfile> save(MyProfile profile);
}

class MyProfileRemoteDataSourceImpl implements MyProfileRemoteDataSource {
  MyProfileRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  @override
  Future<MyProfile?> mine() async {
    final Object? res;
    try {
      res = await _net.getAPICall(endpoint: '/profiles/me');
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    if (res is SuccessResponse) {
      final d = res.data;
      return d is Map<String, dynamic> ? parse(d) : null;
    }
    if (res is ErrorResponse) {
      if (res.errorCode == '404') return null; // no profile yet
      throw serverExceptionFrom(res);
    }
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  @override
  Future<MyProfile> save(MyProfile p) async {
    final Object? res;
    try {
      res = await _net.putAPICall(
        endpoint: '/profiles/me',
        data: {
          'name': p.name.trim(),
          'dob': p.dob!.toUtc().toIso8601String(),
          'gender': p.gender,
          'showMe': p.showMe,
          'bio': p.bio.trim(),
          'job': p.job.trim(),
          'photos': p.photos,
          'prompts': [
            for (final q in p.prompts)
              if (q.answer.trim().isNotEmpty)
                {'question': q.question, 'answer': q.answer.trim()},
          ],
          'interests': p.interests,
        },
      );
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    if (res is SuccessResponse) {
      final d = res.data;
      if (d is Map<String, dynamic>) return parse(d);
    }
    if (res is ErrorResponse) throw serverExceptionFrom(res);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  /// Server profile JSON → entity. Photos arrive as `[{url, order, isPrimary}]`.
  static MyProfile parse(Map<String, dynamic> j) {
    final rawPhotos =
        (j['photos'] as List<dynamic>? ?? const []).whereType<Map>().toList()
          ..sort(
            (a, b) => ((a['order'] as num?) ?? 0).compareTo(
              (b['order'] as num?) ?? 0,
            ),
          );
    return MyProfile(
      name: (j['name'] ?? '').toString(),
      dob: DateTime.tryParse((j['dob'] ?? '').toString())?.toLocal(),
      gender: j['gender']?.toString(),
      showMe: (j['showMe'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      bio: (j['bio'] ?? '').toString(),
      job: (j['job'] ?? '').toString(),
      photos: rawPhotos
          .map((p) => (p['url'] ?? '').toString())
          .where((u) => u.isNotEmpty)
          .toList(),
      prompts: (j['prompts'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (p) => PromptAnswer(
              question: (p['question'] ?? '').toString(),
              answer: (p['answer'] ?? '').toString(),
            ),
          )
          .toList(),
      interests: (j['interests'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      isDiscoverable: j['isDiscoverable'] == true,
    );
  }
}
