import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/features/profile/data/datasources/my_profile_remote_data_source.dart';
import 'package:rasa/features/profile/domain/entities/my_profile.dart';

import '../../helpers/fake_networking.dart';

SuccessResponse ok(dynamic data) => SuccessResponse(
  successMessage: 'ok',
  statusCode: '200',
  data: data,
  rawData: {'data': data},
);

ErrorResponse err(String status, String message) => ErrorResponse(
  errorMessage: message,
  errorCode: status,
  data: null,
  rawData: {
    'success': false,
    'error': {'code': 'X', 'message': message},
  },
);

void main() {
  final adult = DateTime(DateTime.now().year - 24, 1, 1);

  MyProfile complete() => MyProfile(
    name: 'Kavya',
    dob: adult,
    gender: 'female',
    photos: const ['https://img/1.jpg'],
    bio: 'Chai > coffee',
    interests: const ['Cafés', 'Trekking', 'Music'],
  );

  group('MyProfile completeness (mirrors the server rule)', () {
    test('an empty profile is 0% and misses everything', () {
      const p = MyProfile();
      expect(p.isComplete, isFalse);
      expect(p.completion, 0);
      expect(p.missing, ['basics', 'photo', 'bio', 'vibes']);
    });

    test(
      'photo + bio + 3 vibes + basics is complete (80%), a prompt makes 100%',
      () {
        final p = complete();
        expect(p.isComplete, isTrue);
        expect(p.missing, isEmpty);
        expect(p.completion, 80);
        final withPrompt = p.copyWith(
          prompts: const [
            PromptAnswer(question: 'Mera perfect Sunday…', answer: 'Poha'),
          ],
        );
        expect(withPrompt.completion, 100);
      },
    );

    test('no photo, no bio or fewer than 3 vibes is not complete', () {
      expect(complete().copyWith(photos: const []).isComplete, isFalse);
      expect(complete().copyWith(bio: '   ').isComplete, isFalse);
      expect(
        complete().copyWith(interests: const ['Cafés', 'Music']).isComplete,
        isFalse,
      );
    });

    test('under-18 birthdays never count as basics', () {
      final teen = DateTime(DateTime.now().year - 16, 1, 1);
      expect(complete().copyWith(dob: () => teen).hasBasics, isFalse);
    });
  });

  group('MyProfileRemoteDataSource', () {
    late FakeNetworking net;
    late MyProfileRemoteDataSourceImpl ds;

    setUp(() {
      net = FakeNetworking();
      ds = MyProfileRemoteDataSourceImpl(networking: net);
    });

    test('404 means no profile yet → null', () async {
      net.response = err('404', 'Create your profile first');
      expect(await ds.mine(), isNull);
      expect(net.lastCall.endpoint, '/profiles/me');
    });

    test('parses photos (ordered maps), prompts and interests', () async {
      net.response = ok({
        'name': 'Kavya',
        'dob': '2001-05-10T00:00:00.000Z',
        'gender': 'female',
        'bio': 'Hi',
        'photos': [
          {'url': 'b.jpg', 'order': 1, 'isPrimary': false},
          {'url': 'a.jpg', 'order': 0, 'isPrimary': true},
        ],
        'prompts': [
          {'question': 'Q', 'answer': 'A'},
        ],
        'interests': ['Cafés'],
        'isDiscoverable': false,
      });
      final p = (await ds.mine())!;
      expect(p.name, 'Kavya');
      expect(p.photos, ['a.jpg', 'b.jpg']);
      expect(p.prompts.single.answer, 'A');
      expect(p.interests, ['Cafés']);
      expect(p.dob!.toUtc().year, 2001);
    });

    test(
      'save PUTs the builder fields and drops empty prompt answers',
      () async {
        net.response = ok({
          'name': 'Kavya',
          'photos': [],
          'isDiscoverable': true,
        });
        final saved = await ds.save(
          complete().copyWith(
            prompts: const [
              PromptAnswer(question: 'Q1', answer: ' yes '),
              PromptAnswer(question: 'Q2', answer: '  '),
            ],
          ),
        );
        expect(saved.isDiscoverable, isTrue);
        final call = net.lastCall;
        expect(call.method, 'PUT');
        expect(call.endpoint, '/profiles/me');
        final body = call.data! as Map<String, dynamic>;
        expect(body['photos'], ['https://img/1.jpg']);
        expect(body['interests'], ['Cafés', 'Trekking', 'Music']);
        expect(body['prompts'], [
          {'question': 'Q1', 'answer': 'yes'},
        ]);
      },
    );
  });
}
