import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/account/data/datasources/account_remote_data_source.dart';
import 'package:rasa/features/account/data/repositories/account_repository_impl.dart';
import 'package:rasa/features/account/domain/entities/deletion_check.dart';
import 'package:rasa/features/account/domain/failures/account_failures.dart';
import 'package:rasa/features/account/domain/repositories/account_repository.dart';
import 'package:rasa/features/account/presentation/delete/pages/delete_account_page.dart';
import 'package:rasa/features/auth/domain/repositories/auth_repository.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_networking.dart';
import '../../helpers/preview.dart';
import '../profile/look.dart';

class _Account implements AccountRepository {
  Either<Failure, DeletionCheck> check = const Right(
    DeletionCheck(canDelete: true, hasPlus: true, upcomingTickets: 2),
  );
  Either<Failure, Unit> deletion = const Right(unit);
  int checks = 0;
  int deletions = 0;

  @override
  Future<Either<Failure, DeletionCheck>> checkDeletion() async {
    checks++;
    return check;
  }

  @override
  Future<Either<Failure, Unit>> deleteAccount() async {
    deletions++;
    return deletion;
  }
}

SuccessResponse _ok(Object data) => SuccessResponse(
  successMessage: '',
  statusCode: '200',
  rawData: {'success': true, 'data': data},
  data: data,
);

void main() {
  final words = AppStrings.english.account;

  group('data', () {
    late FakeNetworking net;
    late AccountRepositoryImpl repo;
    setUp(() {
      net = FakeNetworking();
      repo = AccountRepositoryImpl(
        remote: AccountRemoteDataSourceImpl(networking: net),
      );
    });

    test('reads what is unfinished and what is lost', () async {
      net.response = _ok({
        'canDelete': false,
        'blockers': [
          {'code': 'trips', 'count': 1},
          {'code': 'something_new', 'count': 1},
        ],
        'losing': {'plusUntil': '2027-01-01T00:00:00Z', 'upcomingTickets': 3},
      });
      final res = await repo.checkDeletion();
      expect(net.lastCall.endpoint, Endpoints.accountDeletion);
      expect(
        res.toNullable(),
        const DeletionCheck(
          blockers: [DeletionBlocker.trips],
          hasPlus: true,
          upcomingTickets: 3,
        ),
      );
    });

    test('deletes with the confirming word', () async {
      net.response = _ok({'deleted': true});
      expect((await repo.deleteAccount()).isRight(), isTrue);
      expect(net.lastCall.method, 'DELETE');
      expect(net.lastCall.endpoint, Endpoints.account);
      expect(net.lastCall.data, {'confirm': 'DELETE'});
    });

    test('an answer without "deleted" is not a deletion', () async {
      net.response = _ok(<String, dynamic>{});
      expect((await repo.deleteAccount()).isLeft(), isTrue);
    });
  });

  group('page', () {
    late _Account account;
    late FakeAuthRepository auth;
    setUp(() {
      account = _Account();
      auth = FakeAuthRepository();
      sl
        ..registerSingleton<AccountRepository>(account)
        ..registerSingleton<AuthRepository>(auth);
      registerAuthFeature();
      registerAccountFeature();
    });
    tearDown(sl.reset);

    Widget withAuth(Widget app) =>
        BlocProvider(create: (_) => sl<AuthBloc>(), child: app);

    Future<void> pump(WidgetTester tester) async {
      usePhone(tester, width: 400, height: 1400);
      await tester.pumpWidget(
        withAuth(
          MaterialApp(theme: AppTheme.light, home: const DeleteAccountPage()),
        ),
      );
      await settle(tester);
    }

    testWidgets('needs the tick, then deletes and signs out', (tester) async {
      await pump(tester);
      expect(find.text(words.lostPlus), findsOneWidget);
      expect(find.text(words.lostTickets(2)), findsOneWidget);
      final button = find.byKey(const Key('deleteAccount_delete'));
      await tester.tap(button);
      await settle(tester);
      expect(account.deletions, 0);

      await tester.tap(find.byKey(const Key('deleteAccount_understand')));
      await tester.pump();
      await tester.tap(button);
      await settle(tester);
      expect(account.deletions, 1);
      expect(auth.signOutCount, 1);
    });

    testWidgets('lists what has to be finished and offers no delete', (
      tester,
    ) async {
      account.check = const Right(
        DeletionCheck(
          blockers: [DeletionBlocker.trips, DeletionBlocker.hostPayouts],
        ),
      );
      await pump(tester);
      expect(find.text(words.blockerTrips), findsOneWidget);
      expect(find.text(words.blockerPayouts), findsOneWidget);
      expect(find.byKey(const Key('deleteAccount_delete')), findsNothing);
      await tester.tap(find.byKey(const Key('deleteAccount_checkAgain')));
      await settle(tester);
      expect(account.checks, 2);
    });

    testWidgets('a failed deletion keeps the user signed in', (tester) async {
      account.deletion = Left(NetworkFailure());
      await pump(tester);
      await tester.tap(find.byKey(const Key('deleteAccount_understand')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('deleteAccount_delete')));
      await settle(tester);
      expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);
      expect(auth.signOutCount, 0);
    });

    testWidgets('something new to finish is shown', (tester) async {
      account.deletion = Left(DeletionBlockedFailure());
      await pump(tester);
      await tester.tap(find.byKey(const Key('deleteAccount_understand')));
      await tester.pump();
      account.check = const Right(
        DeletionCheck(blockers: [DeletionBlocker.spaBookings]),
      );
      await tester.tap(find.byKey(const Key('deleteAccount_delete')));
      await settle(tester);
      expect(find.text(words.blockerSpa), findsOneWidget);
      expect(auth.signOutCount, 0);
    });

    lookTest(
      'delete_account',
      () => const DeleteAccountPage(),
      wrap: (app) => withAuth(app),
    );
  });
}
