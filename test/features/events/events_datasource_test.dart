import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/features/events/data/datasources/events_remote_data_source.dart';

import '../../helpers/fake_networking.dart';

SuccessResponse ok(dynamic data) => SuccessResponse(
  successMessage: 'ok',
  statusCode: '200',
  data: data,
  rawData: {},
);

void main() {
  late FakeNetworking net;
  late EventsRemoteDataSource ds;

  setUp(() {
    net = FakeNetworking();
    ds = EventsRemoteDataSourceImpl(networking: net);
  });

  test('browse parses events + coordinates', () async {
    net.response = ok({
      'items': [
        {
          '_id': 'e1',
          'title': 'Startup Mixer',
          'city': 'Bhopal',
          'venue': 'The Lakeview',
          'location': {
            'coordinates': [77.4, 23.2],
          },
          'startAt': '2026-11-29T13:30:00.000Z',
          'priceMinor': 39900,
          'capacity': 80,
          'ticketsSold': 64,
          'nearbyEnabled': true,
        },
      ],
    });
    final list = await ds.browse();
    expect(list.single.title, 'Startup Mixer');
    expect(list.single.lng, 77.4);
    expect(list.single.ticketsSold, 64);
    expect(list.single.nearbyEnabled, true);
  });

  test('buyTicket parses the pending ticket', () async {
    net.response = ok({
      '_id': 't1',
      'code': 'EV-ABCD',
      'status': 'pending_payment',
      'totalMinor': 79800,
    });
    final t = await ds.buyTicket(eventId: 'e1', quantity: 2);
    expect(t.code, 'EV-ABCD');
    expect(t.totalMinor, 79800);
  });

  test('nearby parses the people list', () async {
    net.response = ok([
      {
        'distanceMeters': 120,
        'profile': {
          'name': 'Kavya',
          'job': 'Designer',
          'photos': [
            {'url': 'u'},
          ],
        },
      },
    ]);
    final people = await ds.nearby('e1');
    expect(people.single.name, 'Kavya');
    expect(people.single.distanceMeters, 120);
  });

  test('someone with no name keeps it empty (the page names them)', () async {
    net.response = ok([
      {'distanceMeters': 80, 'profile': <String, dynamic>{}},
    ]);
    final people = await ds.nearby('e1');
    expect(people.single.name, isEmpty);
  });
}
