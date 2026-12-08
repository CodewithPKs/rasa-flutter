import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/events/data/datasources/door_remote_data_source.dart';
import 'package:rasa/features/events/data/repositories/door_repository_impl.dart';
import 'package:rasa/features/events/domain/entities/door_entities.dart';
import 'package:rasa/features/events/domain/failures/door_failures.dart';
import 'package:rasa/features/events/domain/repositories/door_repository.dart';
import 'package:rasa/features/events/presentation/door/pages/door_page.dart';
import 'package:rasa/features/events/presentation/door/pages/hosted_events_page.dart';

import '../../helpers/fake_networking.dart';
import '../../helpers/preview.dart';
import '../profile/look.dart';

final _night = HostedEvent(
  id: 'e1',
  title: 'Garba night',
  startAt: DateTime(2035, 1, 5, 19, 30),
  venue: 'Lal Parade Ground',
  sold: 64,
  checkedIn: 11,
);

final _past = HostedEvent(
  id: 'e0',
  title: 'Open mic',
  startAt: DateTime(2025, 1, 5, 19, 30),
  venue: 'Rajwada Rooftop',
  sold: 20,
  checkedIn: 18,
);

class _Door implements DoorRepository {
  Either<Failure, List<HostedEvent>> events = Right([_past, _night]);
  Either<Failure, Admission> answer = const Right(
    Admission(holderName: 'Asha', quantity: 2, sold: 64, checkedIn: 13),
  );
  final List<String> codes = [];

  @override
  Future<Either<Failure, List<HostedEvent>>> hostedEvents() async => events;

  @override
  Future<Either<Failure, Admission>> checkIn({
    required String eventId,
    required String code,
  }) async {
    codes.add('$eventId $code');
    return answer;
  }
}

SuccessResponse _ok(Object data) => SuccessResponse(
  successMessage: '',
  statusCode: '200',
  rawData: {'success': true, 'data': data},
  data: data,
);

void main() {
  final words = AppStrings.english.events;

  group('data', () {
    late FakeNetworking net;
    late DoorRepositoryImpl repo;
    setUp(() {
      net = FakeNetworking();
      repo = DoorRepositoryImpl(
        remote: DoorRemoteDataSourceImpl(networking: net),
      );
    });

    test('reads the hosted events', () async {
      net.response = _ok([
        {
          'id': 'e1',
          'title': 'Garba night',
          'startAt': _night.startAt.toUtc().toIso8601String(),
          'venue': 'Lal Parade Ground',
          'sold': 64,
          'checkedIn': 11,
        },
        {'id': 'broken'},
      ]);
      expect((await repo.hostedEvents()).toNullable(), [_night]);
      expect(net.lastCall.endpoint, Endpoints.hostedEvents);
    });

    test('checks one code in', () async {
      net.response = _ok({
        'holderName': 'Asha',
        'quantity': 2,
        'sold': 64,
        'checkedIn': 13,
      });
      final res = await repo.checkIn(eventId: 'e1', code: 'EV-1');
      expect(res.toNullable()?.holderName, 'Asha');
      expect(net.lastCall.pathParameters, {'id': 'e1'});
      expect(net.lastCall.data, {'code': 'EV-1'});
    });

    test('a refused ticket says which problem it has', () async {
      net.response = ErrorResponse(
        errorMessage: 'Already checked in',
        errorCode: '400',
        data: null,
        rawData: {
          'success': false,
          'error': {'code': 'ALREADY_IN', 'message': 'Already checked in'},
        },
      );
      final failure = (await repo.checkIn(eventId: 'e1', code: 'x')).getLeft();
      expect(
        (failure.toNullable()! as TicketRefusedFailure).problem,
        TicketProblem.alreadyIn,
      );
    });
  });

  group('pages', () {
    late _Door door;
    setUp(() {
      door = _Door();
      sl.registerSingleton<DoorRepository>(door);
      registerDoorFeature();
    });
    tearDown(sl.reset);

    Future<void> pump(WidgetTester tester, Widget page) async {
      usePhone(tester, width: 400, height: 1000);
      await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: page));
      await settle(tester);
    }

    Future<void> type(WidgetTester tester, String code) async {
      await tester.enterText(find.byType(EditableText), code);
      await tester.tap(find.byKey(const Key('door_letIn')));
      await settle(tester);
    }

    testWidgets('upcoming events come first and open their door', (
      tester,
    ) async {
      await pump(tester, const HostedEventsPage());
      final next = find.byKey(const Key('hosted_e1'));
      final old = find.byKey(const Key('hosted_e0'));
      expect(tester.getTopLeft(next).dy, lessThan(tester.getTopLeft(old).dy));
      await tester.tap(next);
      await settle(tester);
      expect(find.byType(DoorPage), findsOneWidget);
      expect(find.text(words.insideOf(11, 64)), findsOneWidget);
    });

    testWidgets('no events offers to organise one', (tester) async {
      door.events = const Right([]);
      await pump(tester, const HostedEventsPage());
      expect(find.byKey(const Key('hosted_organise')), findsOneWidget);
    });

    testWidgets('a good ticket is let in, counted and cleared', (tester) async {
      await pump(tester, DoorPage(event: _night));
      await type(tester, 'EV-7K2M');
      expect(door.codes, ['e1 EV-7K2M']);
      expect(find.byKey(const Key('door_in')), findsOneWidget);
      expect(find.text(words.doorWelcome('Asha')), findsOneWidget);
      expect(find.text(words.doorPeople(2)), findsOneWidget);
      expect(find.text(words.insideOf(13, 64)), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
    });

    testWidgets('a used ticket is refused and not counted', (tester) async {
      door.answer = Left(TicketRefusedFailure(TicketProblem.alreadyIn));
      await pump(tester, DoorPage(event: _night));
      await type(tester, 'EV-7K2M');
      expect(find.byKey(const Key('door_refused')), findsOneWidget);
      expect(find.text(words.doorAlreadyIn), findsOneWidget);
      expect(find.text(words.insideOf(11, 64)), findsOneWidget);
    });

    testWidgets('no internet is not a refusal', (tester) async {
      door.answer = Left(NetworkFailure());
      await pump(tester, DoorPage(event: _night));
      await type(tester, 'EV-7K2M');
      expect(find.text(words.doorNotChecked), findsOneWidget);
      expect(find.text(words.doorStop), findsNothing);
    });

    testWidgets('an empty code asks for one', (tester) async {
      await pump(tester, DoorPage(event: _night));
      await tester.tap(find.byKey(const Key('door_letIn')));
      await settle(tester);
      expect(door.codes, isEmpty);
      expect(find.text(words.ticketCodeMissing), findsOneWidget);
    });

    lookTest('hosted_events', () => const HostedEventsPage());
    lookTest(
      'door',
      () => DoorPage(event: _night),
      act: (tester, _) => type(tester, 'EV-7K2M'),
    );
  });
}
