import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/features/dating/data/datasources/dating_remote_data_source.dart';

import '../../helpers/fake_networking.dart';

SuccessResponse ok(dynamic data) => SuccessResponse(
  successMessage: 'ok',
  statusCode: '200',
  data: data,
  rawData: {},
);

void main() {
  late FakeNetworking net;
  late DatingRemoteDataSource ds;

  setUp(() {
    net = FakeNetworking();
    ds = DatingRemoteDataSourceImpl(networking: net);
  });

  test('feed parses profile cards and photo urls', () async {
    net.response = ok({
      'items': [
        {
          'userId': 'u2',
          'name': 'Kavya',
          'age': 26,
          'job': 'Product designer',
          'photos': [
            {'url': 'https://cdn/k.jpg', 'isPrimary': true},
          ],
          'interests': ['Cafés', 'Trekking'],
          'prompts': [
            {'question': 'Perfect Sunday', 'answer': 'Poha + long drive'},
          ],
        },
      ],
    });
    final list = await ds.feed();
    expect(list.single.name, 'Kavya');
    expect(list.single.firstPhoto, 'https://cdn/k.jpg');
    expect(list.single.interests, contains('Trekking'));
    expect(list.single.prompts.single.answer, 'Poha + long drive');
  });

  test('swipe reports a match + conversation', () async {
    net.response = ok({
      'matched': true,
      'match': {'id': 'm1', 'conversationId': 'c1'},
    });
    final r = await ds.swipe(toUser: 'u2', type: 'like');
    expect(r.matched, true);
    expect(r.conversationId, 'c1');
  });

  test('hidden photos yield an empty photo list', () async {
    net.response = ok({
      'items': [
        {'userId': 'u3', 'name': 'Sara', 'photos': <dynamic>[]},
      ],
    });
    final list = await ds.feed();
    expect(list.single.photosHidden, true);
  });
}
