import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/features/plus/data/datasources/plus_remote_data_source.dart';

import '../../helpers/fake_networking.dart';

void main() {
  test('plans parses the subscription catalogue', () async {
    final net = FakeNetworking();
    net.response = SuccessResponse(
      successMessage: 'ok',
      statusCode: '200',
      data: [
        {
          'plan': 'monthly',
          'priceMinor': 4900,
          'days': 30,
          'label': 'Rasa Plus — Monthly',
        },
        {
          'plan': 'yearly',
          'priceMinor': 39900,
          'days': 365,
          'label': 'Rasa Plus — Yearly',
        },
      ],
      rawData: {},
    );
    final ds = PlusRemoteDataSourceImpl(networking: net);
    final plans = await ds.plans();
    expect(plans.length, 2);
    expect(plans.first.plan, 'monthly');
    expect(plans.first.priceMinor, 4900);
    expect(plans.last.days, 365);
  });
}
