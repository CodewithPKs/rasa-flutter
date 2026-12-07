import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/safety/data/models/safety_models.dart';
import 'package:rasa/features/safety/domain/entities/safety_entities.dart';
import 'package:rasa/features/safety/domain/failures/safety_failures.dart';
import 'package:rasa/features/safety/domain/repositories/safety_repository.dart';
import 'package:rasa/features/safety/domain/usecases/safety_usecases.dart';
import 'package:rasa/features/safety/presentation/blocked_users/pages/blocked_users_page.dart';
import 'package:rasa/features/safety/presentation/safety_actions/bloc/safety_actions_bloc.dart';
import 'package:rasa/features/safety/presentation/safety_actions/widgets/safety_actions_sheet.dart';
import 'package:rasa/features/safety/presentation/safety_center/bloc/safety_center_bloc.dart';
import 'package:rasa/features/safety/presentation/safety_center/pages/safety_center_page.dart';
import 'package:rasa/features/safety/presentation/trusted_contacts/bloc/trusted_contacts_bloc.dart';
import 'package:rasa/features/safety/presentation/trusted_contacts/pages/trusted_contacts_page.dart';
import 'package:rasa/features/safety/presentation/utils/safety_failure_message.dart';

import '../../helpers/fake_safety.dart';

void main() {
  group('models round-trip', () {
    test('trusted contact', () {
      const json = {'name': 'Mummy', 'phone': '919876543210'};
      final e = TrustedContactModel.fromJson(json).toEntity();
      expect(e.display, '+91 98765 43210');
      expect(TrustedContactModel.fromEntity(e).toJson(), json);
    });

    test('SOS receipt keeps contacts and helplines', () {
      const json = {
        'id': 'sos1',
        'contacts': [
          {'name': 'Ankit', 'phone': '919811122233'},
        ],
        'helplines': [
          {'label': 'Police / ambulance', 'number': '112'},
        ],
      };
      final e = SosReceiptModel.fromJson(json).toEntity();
      expect(e.contacts.single.name, 'Ankit');
      expect(SosReceiptModel.fromEntity(e).toJson(), json);
    });

    test('SOS receipt with no helplines falls back to India\'s numbers', () {
      final e = SosReceiptModel.fromJson(const {'id': 'x'}).toEntity();
      expect(e.helplines.map((h) => h.number), contains('112'));
      expect(e.helplines.map((h) => h.number), contains('14416'));
    });

    test('blocked user', () {
      const json = {
        'userId': 'u1',
        'name': 'Rahul',
        'photo': 'https://p/1.jpg',
        'blockedAt': '2026-12-01T10:00:00.000Z',
      };
      final e = BlockedUserModel.fromJson(json).toEntity();
      expect(e.blockedAt, DateTime.utc(2026, 12, 1, 10));
      expect(BlockedUserModel.fromEntity(e).toJson(), json);
    });

    test(
      'a blocked user with no name keeps it empty (the page names them)',
      () {
        final e = BlockedUserModel.fromJson(const {'userId': 'u1'}).toEntity();
        expect(e.name, isEmpty);
      },
    );
  });

  group('words', () {
    test('the SOS text carries the map link, or asks for a call without', () {
      final words = AppStrings.english.safety;
      const url = 'https://maps.google.com/?q=23.259900,77.412600';
      expect(words.sosMessage(url), startsWith('SOS from Rasa'));
      expect(words.sosMessage(url), contains(url));
      expect(words.sosMessage(null), contains('could not share my location'));
      expect(AppStrings.hinglish.safety.sosMessage(url), contains(url));
      expect(
        AppStrings.hinglish.safety.sosMessage(null),
        contains('location share nahi ho paayi'),
      );
    });

    test('known helplines get the app\'s words, others keep the server\'s', () {
      expect(AppStrings.english.safety.helplineLabel('181'), 'Women helpline');
      expect(
        AppStrings.hinglish.safety.helplineLabel('181'),
        'Mahila helpline',
      );
      expect(AppStrings.english.safety.helplineLabel('999'), isNull);
    });

    test('failures: the server\'s words as they are, the app\'s own in the '
        'app language', () {
      final en = AppStrings.english;
      final hi = AppStrings.hinglish;
      expect(
        safetyFailureMessage(
          ServerFailure(errorCode: 'X', message: 'Nope'),
          hi,
        ),
        'Nope',
      );
      expect(safetyFailureMessage(NetworkFailure(), hi), hi.common.noInternet);
      expect(
        safetyFailureMessage(ContactsPermissionFailure(), en),
        en.safety.contactsPermissionOff,
      );
      expect(
        safetyFailureMessage(NoContactsFailure(), hi),
        hi.safety.noContactNumbers,
      );
      expect(
        safetyFailureMessage(ServerFailure(errorCode: 'INVALID_RESPONSE'), en),
        en.common.somethingBroke,
      );
    });
  });

  group('SafetyCenterBloc', () {
    late FakeSafetyRepository repo;
    late FakeExternalActions actions;
    SafetyCenterBloc build() => SafetyCenterBloc(
      getTrustedContacts: GetTrustedContacts(repo),
      getSosLocation: GetSosLocation(repo),
      raiseSos: RaiseSos(repo),
      actions: actions,
    );

    setUp(() {
      repo = FakeSafetyRepository();
      actions = FakeExternalActions();
    });

    test(
      'holding SOS gets the location, logs it and offers the contacts',
      () async {
        final bloc = build()..add(const SafetyCenterOpened());
        await bloc.stream.firstWhere(
          (s) => s.status == SafetyCenterStatus.ready,
        );
        bloc.add(const SosHeld());
        final s = await bloc.stream.firstWhere(
          (s) => s.sosPhase == SosPhase.ready,
        );
        expect(s.logged, isTrue);
        expect(s.receipt!.contacts.single.name, 'Mummy');
        expect(
          s.location?.mapUrl,
          'https://maps.google.com/?q=23.259900,77.412600',
        );
        expect(repo.sosSent.single, isNotNull);

        final message = AppStrings.english.safety.sosMessage(
          s.location?.mapUrl,
        );
        bloc.add(SosTextTapped(message));
        bloc.add(const SosCallTapped('112'));
        await Future<void>.delayed(Duration.zero);
        expect(actions.texts.single, '919876543210|$message');
        expect(actions.texts.single, startsWith('919876543210|SOS from Rasa'));
        expect(actions.calls.single, '112');

        bloc.add(SosWhatsAppTapped(s.receipt!.contacts.single, message));
        bloc.add(SosShareTapped(message));
        await Future<void>.delayed(Duration.zero);
        expect(actions.whatsApps.single, '919876543210|$message');
        expect(actions.shares.single, message);
        await bloc.close();
      },
    );

    test(
      'offline: still shows every way to get help, just not logged',
      () async {
        repo.sosFailure = NetworkFailure();
        repo.location = null;
        final bloc = build()..add(const SafetyCenterOpened());
        await bloc.stream.firstWhere(
          (s) => s.status == SafetyCenterStatus.ready,
        );
        bloc.add(const SosHeld());
        final s = await bloc.stream.firstWhere(
          (s) => s.sosPhase == SosPhase.ready,
        );
        expect(s.logged, isFalse);
        expect(s.receipt!.contacts, isNotEmpty);
        expect(s.receipt!.helplines.map((h) => h.number), contains('112'));
        expect(s.location, isNull);
        await bloc.close();
      },
    );

    test('a dialer that will not open is reported back once', () async {
      actions.ok = false;
      final bloc = build();
      bloc.add(const SosCallTapped('112'));
      final s = await bloc.stream.firstWhere((s) => s.launchFailedTick == 1);
      expect(s.launchFailedNumber, '112');
      await bloc.close();
    });
  });

  group('SafetyActionsBloc', () {
    test('a report with a reason reports and blocks', () async {
      final repo = FakeSafetyRepository();
      final bloc = SafetyActionsBloc(
        reportUser: ReportUser(repo),
        blockUser: BlockUser(repo),
      );
      bloc
        ..add(const SafetyStepChosen(SafetyStep.report))
        ..add(const ReportReasonPicked(ReportReason.scam))
        ..add(
          const ReportSubmitted(
            targetUserId: 'u2',
            context: ReportContext.chat,
          ),
        );
      final s = await bloc.stream.firstWhere((s) => s.outcome != null);
      expect(s.outcome, const SafetyOutcome(reported: true, blocked: true));
      expect(repo.reported.single, 'u2:scam:chat');
      expect(repo.blockedIds.single, 'u2');
      await bloc.close();
    });

    test('a failed report keeps the sheet open with the reason', () async {
      final repo = FakeSafetyRepository()
        ..reportFailure = ServerFailure(errorCode: 'x', message: 'Try again');
      final bloc = SafetyActionsBloc(
        reportUser: ReportUser(repo),
        blockUser: BlockUser(repo),
      );
      bloc
        ..add(const ReportReasonPicked(ReportReason.harassment))
        ..add(
          const ReportSubmitted(
            targetUserId: 'u2',
            context: ReportContext.profile,
          ),
        );
      final s = await bloc.stream.firstWhere((s) => s.failure != null);
      expect(s.outcome, isNull);
      expect(s.failure!.message, 'Try again');
      await bloc.close();
    });
  });

  group('TrustedContactsBloc', () {
    test('at most 3 people, every row complete before saving', () async {
      final repo = FakeSafetyRepository()..contacts = const [];
      final bloc = TrustedContactsBloc(
        getTrustedContacts: GetTrustedContacts(repo),
        saveTrustedContacts: SaveTrustedContacts(repo),
      )..add(const TrustedContactsOpened());
      await bloc.stream.firstWhere(
        (s) => s.status == TrustedContactsStatus.ready,
      );
      for (var i = 0; i < 4; i++) {
        bloc.add(const TrustedContactAdded());
      }
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.rows.length, 3);
      expect(bloc.state.canSave, isFalse);

      final ids = bloc.state.rows.map((r) => r.id).toList();
      bloc
        ..add(TrustedContactRemoved(ids[1]))
        ..add(TrustedContactRemoved(ids[2]))
        ..add(TrustedContactEdited(ids[0], name: 'Didi', phone: '98765 43210'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.canSave, isTrue);
      bloc.add(const TrustedContactsSaved());
      final s = await bloc.stream.firstWhere((s) => s.savedTick == 1);
      expect(s.saved!.single.name, 'Didi');
      await bloc.close();
    });
  });

  group('pages', () {
    late FakeSafetyRepository repo;
    late FakeExternalActions actions;
    setUp(() {
      repo = FakeSafetyRepository();
      actions = FakeExternalActions();
      sl
        ..registerSingleton<SafetyRepository>(repo)
        ..registerSingleton<ExternalActions>(actions);
      registerSafetyFeature();
    });
    tearDown(sl.reset);

    /// English unless [strings] is given.
    Future<void> pump(
      WidgetTester tester,
      Widget page, {
      AppStrings? strings,
    }) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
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

    Future<void> holdSos(WidgetTester tester) async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('safety_sosButton'))),
      );
      await tester.pump(const Duration(seconds: 2, milliseconds: 100));
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('safety center: holding SOS shows the help panel', (
      tester,
    ) async {
      await pump(tester, const SafetyCenterPage());
      expect(tester.takeException(), isNull);
      expect(find.text('Mummy'), findsOneWidget);

      await holdSos(tester);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('sos_panel')), findsOneWidget);
      expect(find.byKey(const Key('sos_textContacts')), findsOneWidget);
      expect(
        find.text(AppStrings.english.safety.textMyLocation(1, 'Mummy')),
        findsOneWidget,
      );
      expect(
        find.text(AppStrings.english.safety.helplineLabel('181')!),
        findsOneWidget,
      );
    });

    testWidgets('safety center in Hinglish: words and the SOS text', (
      tester,
    ) async {
      final words = AppStrings.hinglish.safety;
      await pump(
        tester,
        const SafetyCenterPage(),
        strings: AppStrings.hinglish,
      );
      expect(tester.takeException(), isNull);
      expect(find.text(words.centerTitle), findsOneWidget);
      expect(find.text(words.blockedPeople), findsOneWidget);
      expect(find.text(words.sosHowItWorks), findsOneWidget);
      expect(find.text(words.tips.first), findsOneWidget);

      await holdSos(tester);
      expect(tester.takeException(), isNull);
      expect(find.text(words.getHelpNow), findsOneWidget);
      expect(find.text(words.textMyLocation(1, 'Mummy')), findsOneWidget);
      expect(find.text(words.helplineLabel('181')!), findsOneWidget);

      await tester.tap(find.byKey(const Key('sos_textContacts')));
      await tester.pump();
      expect(
        actions.texts.single,
        '919876543210|'
        '${words.sosMessage('https://maps.google.com/?q=23.259900,77.412600')}',
      );
    });

    testWidgets('trusted contacts page builds with the saved person', (
      tester,
    ) async {
      await pump(tester, const TrustedContactsPage());
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('trusted_save')), findsOneWidget);
      expect(find.byKey(const Key('trusted_add')), findsOneWidget);
    });

    testWidgets('blocked people lists who you blocked', (tester) async {
      await pump(tester, const BlockedUsersPage());
      expect(tester.takeException(), isNull);
      expect(find.text('Rahul'), findsOneWidget);
      expect(find.byKey(const Key('unblock_u9')), findsOneWidget);
      expect(find.text(AppStrings.english.safety.unblock), findsOneWidget);
    });

    testWidgets('blocked people: someone with no name is a "Rasa user"', (
      tester,
    ) async {
      repo.blockedPeople = const [BlockedUser(userId: 'u7', name: '')];
      await pump(tester, const BlockedUsersPage());
      expect(tester.takeException(), isNull);
      expect(
        find.text(AppStrings.english.safety.unnamedPerson),
        findsOneWidget,
      );
    });

    Widget sheetOpener(void Function(SafetyOutcome?) done) => Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () async => done(
              await SafetyActionsSheet.show(
                context,
                targetUserId: 'u2',
                targetName: 'Priya',
                reportContext: ReportContext.profile,
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );

    testWidgets('report sheet: pick a reason and send', (tester) async {
      SafetyOutcome? outcome;
      await pump(tester, sheetOpener((o) => outcome = o));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(
        find.text(AppStrings.english.safety.reportPerson('Priya')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('safety_menuReport')));
      await tester.pumpAndSettle();
      expect(
        find.text(AppStrings.english.safety.reasonFakeProfile),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('report_reason_fake_profile')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('report_submit')));
      await tester.tap(find.byKey(const Key('report_submit')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(outcome, const SafetyOutcome(reported: true, blocked: true));
      expect(repo.reported.single, 'u2:fake_profile:profile');
    });

    testWidgets('report sheet in Hinglish: every reason in plain words', (
      tester,
    ) async {
      final words = AppStrings.hinglish.safety;
      await pump(tester, sheetOpener((_) {}), strings: AppStrings.hinglish);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(words.reportPerson('Priya')), findsOneWidget);
      expect(find.text(words.blockPerson('Priya')), findsOneWidget);
      await tester.tap(find.byKey(const Key('safety_menuReport')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final reason in [
        words.reasonHarassment,
        words.reasonScam,
        words.reasonFakeProfile,
        words.reasonSolicitation,
        words.reasonPaidCompanionship,
        words.reasonNudity,
        words.reasonUnderage,
        words.reasonOther,
      ]) {
        expect(find.text(reason), findsOneWidget);
      }
      await tester.ensureVisible(
        find.byKey(const Key('report_reason_underage')),
      );
      await tester.tap(find.byKey(const Key('report_reason_underage')));
      await tester.pump();
      expect(find.text(words.dangerCall112), findsOneWidget);
    });
  });
}
