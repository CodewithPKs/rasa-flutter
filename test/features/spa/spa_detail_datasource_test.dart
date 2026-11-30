import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/features/spa/data/datasources/spa_detail_remote_data_source.dart';

import '../../helpers/fake_networking.dart';

SuccessResponse ok(Map<String, dynamic> data) => SuccessResponse(
  successMessage: 'ok',
  statusCode: '200',
  data: data,
  rawData: {},
);

void main() {
  late FakeNetworking net;
  late SpaDetailRemoteDataSource ds;

  setUp(() {
    net = FakeNetworking();
    ds = SpaDetailRemoteDataSourceImpl(networking: net);
  });

  test('getDetail parses spa + services + therapists', () async {
    net.response = ok({
      'spa': {
        '_id': 's1',
        'name': 'Neem Tree',
        'city': 'Indore',
        'area': 'Vijay Nagar',
        'photos': <String>[],
        'ratingAvg': 4.8,
        'ratingCount': 412,
        'licenceNo': 'IMC/1',
      },
      'services': [
        {
          '_id': 'svc1',
          'name': 'Swedish massage',
          'durationMin': 60,
          'priceMinor': 149900,
          'homeVisitAvailable': true,
        },
      ],
      'therapists': [
        {
          'name': 'Asha',
          'gender': 'female',
          'languages': ['Hindi'],
          'specialities': ['Swedish', 'Aromatherapy'],
          'experienceYears': 4,
        },
      ],
    });
    final d = await ds.getDetail('s1');
    expect(d.spa.name, 'Neem Tree');
    expect(d.services.single.priceMinor, 149900);
    expect(d.therapists.single.name, 'Asha');
    expect(d.therapists.single.specialities, ['Swedish', 'Aromatherapy']);
    expect(d.therapists.single.experienceYears, 4);
  });

  test('quote parses the price breakdown', () async {
    net.response = ok({
      'serviceName': 'Swedish massage',
      'durationMin': 60,
      'price': {
        'base': 149900,
        'homeVisitFee': 20000,
        'plusDiscount': 0,
        'coinsUsed': 0,
        'taxable': 169900,
        'gst': 30582,
        'total': 200482,
        'gstPercent': 18,
      },
    });
    final q = await ds.quote(spaId: 's1', serviceId: 'svc1', mode: 'at_home');
    expect(q.price.total, 200482);
    expect(q.price.homeVisitFee, 20000);
    expect(q.durationMin, 60);
  });

  test('availability parses slots', () async {
    net.response = ok({
      'date': '2026-12-01',
      'slots': [
        {'time': '10:00', 'available': true},
        {'time': '10:30', 'available': false},
      ],
    });
    final slots = await ds.availability('s1', '2026-12-01', 'svc1');
    expect(slots.length, 2);
    expect(slots.first.available, true);
    expect(slots.last.available, false);
  });
}
