import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/services/error_reporter.dart';
import 'package:rasa/core/services/networking/endpoints.dart';

import '../../helpers/fake_networking.dart';

void main() {
  late FakeNetworking net;

  setUp(() => net = FakeNetworking());

  test('sends one report with the error, trace and context', () async {
    await ErrorReporter(networking: net).report(
      StateError('boom'),
      StackTrace.fromString('#0 main (file.dart:1)'),
      context: 'building SpaDetailPage',
    );
    expect(net.calls.single.method, 'POST');
    expect(net.calls.single.endpoint, Endpoints.clientErrors);
    final body = net.calls.single.data! as Map<String, dynamic>;
    expect(body['message'], 'Bad state: boom');
    expect(body['stack'], contains('file.dart:1'));
    expect(body['context'], 'building SpaDetailPage');
    expect(body['fatal'], false);
  });

  test('the same error twice is reported once', () async {
    final reporter = ErrorReporter(networking: net);
    final trace = StackTrace.fromString('#0 a (x.dart:1)');
    await reporter.report(StateError('same'), trace);
    await reporter.report(StateError('same'), trace);
    expect(net.calls.length, 1);
  });

  test('stops after maxPerRun reports', () async {
    final reporter = ErrorReporter(networking: net, maxPerRun: 3);
    for (var i = 0; i < 6; i++) {
      await reporter.report(StateError('e$i'), null);
    }
    expect(net.calls.length, 3);
  });

  test('long messages are clipped', () async {
    await ErrorReporter(networking: net).report('x' * 2000, null);
    final body = net.calls.single.data! as Map<String, dynamic>;
    expect((body['message'] as String).length, 500);
  });

  test('never throws when the report cannot be sent', () async {
    net.error = Exception('offline');
    await expectLater(
      ErrorReporter(networking: net).report(StateError('x'), null),
      completes,
    );
  });
}
