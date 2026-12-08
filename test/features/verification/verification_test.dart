import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/features/verification/presentation/id_verify/bloc/id_verify_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/verification/data/models/verification_models.dart';
import 'package:rasa/features/verification/domain/entities/verification_entities.dart';
import 'package:rasa/features/verification/domain/repositories/verification_repository.dart';
import 'package:rasa/features/verification/domain/usecases/verification_usecases.dart';
import 'package:rasa/features/verification/presentation/id_verify/pages/id_verify_page.dart';
import 'package:rasa/features/verification/presentation/utils/verification_failure_message.dart';
import 'package:rasa/features/verification/presentation/verify/bloc/verify_bloc.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';

import '../profile/look.dart';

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
  test('an Aadhaar ends in digits; other IDs may end in letters', () {
    const pan = IdVerifyState(docType: IdDocType.pan, last4: '234F');
    expect(pan.last4Ok, isTrue);
    expect(
      pan.copyWith(docType: () => IdDocType.aadhaarMasked).last4Ok,
      isFalse,
    );
    expect(pan.copyWith(last4: '23').last4Ok, isFalse);
  });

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

  test('head office\'s reason is shown as it is, in both languages', () {
    expect(
      AppStrings.english.verification.selfieRejected('Pose doesn’t match'),
      startsWith('Pose doesn’t match. '),
    );
    expect(
      AppStrings.hinglish.verification.idRejected('Blurry photo'),
      contains('Blurry photo'),
    );
    expect(
      AppStrings.english.verification.idRejected(''),
      'Not approved. Please try again.',
    );
  });

  test('failures: the server\'s words as they are, offline in the app '
      'language', () {
    final hi = AppStrings.hinglish;
    expect(
      verificationFailureMessage(
        ServerFailure(errorCode: 'X', message: 'Too many tries'),
        hi,
      ),
      'Too many tries',
    );
    expect(
      verificationFailureMessage(NetworkFailure(), hi),
      hi.common.noInternet,
    );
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

    /// English unless [strings] is given.
    Future<void> pump(
      WidgetTester tester,
      Widget page, {
      AppStrings? strings,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          builder: strings == null
              ? null
              : (context, child) =>
                    AppStringsScope(strings: strings, child: child!),
          home: page,
        ),
      );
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
      expect(
        find.text(AppStrings.english.verification.verifiedTitle),
        findsOneWidget,
      );
    });

    testWidgets('verify page in Hinglish: the steps, then the pose', (
      tester,
    ) async {
      final words = AppStrings.hinglish.verification;
      repo.current = const Verification(
        selfie: VerificationItem(
          status: VerifyStatus.rejected,
          reason: 'Face not clear',
        ),
      );
      await pump(tester, const VerifyPage(), strings: AppStrings.hinglish);
      expect(tester.takeException(), isNull);
      expect(find.text(words.selfieTitle), findsOneWidget);
      expect(find.text(words.notApproved), findsOneWidget);
      expect(find.text(words.selfieRejected('Face not clear')), findsOneWidget);
      expect(find.text(words.introSteps.first), findsOneWidget);
      expect(find.text(words.start), findsOneWidget);

      await tester.tap(find.byKey(const Key('verify_start')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(words.copyThisPose), findsOneWidget);
      // The pose comes from the server and is shown as it is.
      expect(find.text('✌️ Peace sign'), findsOneWidget);
      expect(find.text(words.takeSelfie), findsOneWidget);
    });

    testWidgets('ID page needs a type, last 4 and a photo', (tester) async {
      await pump(tester, const IdVerifyPage());
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('id_type_voter_id')), findsOneWidget);
      expect(
        find.text(AppStrings.english.verification.docVoterId),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('id_submit')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('id_submit')), findsOneWidget);
    });

    testWidgets('ID page in Hinglish, with the masked Aadhaar tip', (
      tester,
    ) async {
      final words = AppStrings.hinglish.verification;
      await pump(tester, const IdVerifyPage(), strings: AppStrings.hinglish);
      expect(tester.takeException(), isNull);
      expect(find.text(words.idTitle), findsOneWidget);
      expect(find.text(words.whichId), findsOneWidget);
      expect(find.text(words.docAadhaarMasked), findsOneWidget);
      final masked = find.byKey(const Key('id_type_aadhaar_masked'));
      await tester.ensureVisible(masked);
      await tester.pump();
      await tester.tap(masked);
      await tester.pump();
      expect(find.text(words.aadhaarMaskedTip), findsOneWidget);
    });

    testWidgets('ID page: someone being checked sees that, in Hinglish', (
      tester,
    ) async {
      repo.current = const Verification(
        id: VerificationItem(status: VerifyStatus.pending),
      );
      await pump(tester, const IdVerifyPage(), strings: AppStrings.hinglish);
      expect(find.byKey(const Key('id_pending')), findsOneWidget);
      expect(
        find.text(AppStrings.hinglish.verification.idPending),
        findsOneWidget,
      );
    });

    lookTest('verification_intro', VerifyPage.new);
    lookTest(
      'verification_pose',
      VerifyPage.new,
      act: (tester, _) async {
        await tester.tap(find.byKey(const Key('verify_start')));
        await settle(tester);
        expect(find.byKey(const Key('verify_camera')), findsOneWidget);
      },
    );
    lookTest('verification_id', IdVerifyPage.new);
    group('checked by Rasa', () {
      setUp(
        () => repo.current = const Verification(
          selfie: VerificationItem(status: VerifyStatus.pending),
          id: VerificationItem(status: VerifyStatus.pending),
        ),
      );
      lookTest('verification_pending', VerifyPage.new);
      lookTest('verification_idPending', IdVerifyPage.new);
    });
  });
}
