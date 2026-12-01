import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/verification/data/models/verification_models.dart';
import 'package:rasa/features/verification/domain/entities/verification_entities.dart';
import 'package:rasa/features/verification/domain/repositories/verification_repository.dart';
import 'package:rasa/features/verification/domain/usecases/verification_usecases.dart';
import 'package:rasa/features/verification/presentation/id_verify/pages/id_verify_page.dart';
import 'package:rasa/features/verification/presentation/verify/bloc/verify_bloc.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';

class _FakeVerification implements VerificationRepository {
  Verification current = const Verification();
  final List<String> sentSelfies = [];

  @override
  Future<Either<Failure, Verification>> status() async => Right(current);

  @override
  Future<Either<Failure, SelfieChallenge>> challenge() async => const Right(
    SelfieChallenge(id: 'c1', code: 'peace', label: '✌️ Peace sign'),
  );

  @override
  Future<Either<Failure, Verification>> submitSelfie({
    required String challengeId,
    required String filePath,
  }) async {
    sentSelfies.add('$challengeId:$filePath');
    current = const Verification(
      selfie: VerificationItem(status: VerifyStatus.pending),
    );
    return Right(current);
  }

  @override
  Future<Either<Failure, Verification>> submitId({
    required IdDocType docType,
    required String last4,
    required String filePath,
  }) async => Right(current);
}

void main() {
  test('verification status round-trips', () {
    const json = {
      'selfie': {'status': 'rejected', 'reason': 'Pose doesn’t match'},
      'id': {'status': 'verified', 'reason': '', 'docType': 'voter_id'},
    };
    final e = VerificationModel.fromJson(json).toEntity();
    expect(e.selfie.status, VerifyStatus.rejected);
    expect(e.selfie.reason, 'Pose doesn’t match');
    expect(e.id.verified, isTrue);
    expect(VerificationModel.fromEntity(e).toJson(), json);
  });

  test('an unknown status reads as unverified', () {
    expect(VerifyStatus.parse('weird'), VerifyStatus.unverified);
  });

  test('selfie challenge round-trips', () {
    const json = {
      'challengeId': 'c1',
      'gesture': {'code': 'peace', 'label': '✌️ Peace sign'},
    };
    final e = SelfieChallengeModel.fromJson(json).toEntity();
    expect(e.code, 'peace');
    expect(SelfieChallengeModel.fromEntity(e).toJson(), json);
  });

  test('start → pose → selfie → sent: now being checked', () async {
    final repo = _FakeVerification();
    final bloc = VerifyBloc(
      getVerification: GetVerification(repo),
      getChallenge: GetSelfieChallenge(repo),
      submitSelfie: SubmitSelfie(repo),
    )..add(const VerifyOpened());
    await bloc.stream.firstWhere((s) => s.status == VerifyPageStatus.ready);
    bloc.add(const VerifyStarted());
    await bloc.stream.firstWhere((s) => s.challenge != null);
    bloc
      ..add(const SelfieTaken('/tmp/me.jpg'))
      ..add(const SelfieSent());
    final s = await bloc.stream.firstWhere(
      (s) => s.verification.selfie.pending,
    );
    expect(s.challenge, isNull);
    expect(repo.sentSelfies.single, 'c1:/tmp/me.jpg');
    await bloc.close();
  });

  group('pages', () {
    late _FakeVerification repo;
    setUp(() {
      repo = _FakeVerification();
      sl.registerSingleton<VerificationRepository>(repo);
      registerVerificationFeature();
    });
    tearDown(sl.reset);

    Future<void> pump(WidgetTester tester, Widget page) async {
      await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: page));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('verify page: start shows the pose to copy', (tester) async {
      await pump(tester, const VerifyPage());
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('verify_start')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('✌️ Peace sign'), findsOneWidget);
      expect(find.byKey(const Key('verify_camera')), findsOneWidget);
    });

    testWidgets('verify page: verified people see the done state', (
      tester,
    ) async {
      repo.current = const Verification(
        selfie: VerificationItem(status: VerifyStatus.verified),
      );
      await pump(tester, const VerifyPage());
      expect(find.byKey(const Key('verify_done')), findsOneWidget);
    });

    testWidgets('ID page needs a type, last 4 and a photo', (tester) async {
      await pump(tester, const IdVerifyPage());
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('id_type_voter_id')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('id_submit')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('id_submit')), findsOneWidget);
    });
  });
}
