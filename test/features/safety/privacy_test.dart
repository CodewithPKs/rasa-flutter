import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/contact_book.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/location/data/datasources/device_location_source.dart';
import 'package:rasa/features/safety/data/datasources/safety_remote_data_source.dart';
import 'package:rasa/features/safety/data/repositories/safety_repository_impl.dart';
import 'package:rasa/features/safety/domain/entities/safety_entities.dart';
import 'package:rasa/features/safety/domain/failures/safety_failures.dart';
import 'package:rasa/features/safety/domain/repositories/safety_repository.dart';
import 'package:rasa/features/safety/domain/usecases/safety_usecases.dart';
import 'package:rasa/features/safety/presentation/privacy/bloc/privacy_bloc.dart';
import 'package:rasa/features/safety/presentation/privacy/pages/privacy_page.dart';

import '../../helpers/fake_networking.dart';
import '../../helpers/fake_safety.dart';
import '../profile/look.dart';

class _NoLocation implements DeviceLocationSource {
  @override
  Future<({double lat, double lng})> current() async =>
      throw UnimplementedError();
}

class _Contacts implements ContactBook {
  _Contacts(this.numbers);
  List<String>? numbers;
  @override
  Future<List<String>?> phoneNumbers() async => numbers;
}

SuccessResponse _ok(Object data) => SuccessResponse(
  successMessage: '',
  statusCode: '200',
  rawData: {'success': true, 'data': data},
  data: data,
);

void main() {
  group('privacy data + repository', () {
    late FakeNetworking net;
    late _Contacts book;
    late SafetyRepositoryImpl repo;

    setUp(() {
      net = FakeNetworking();
      book = _Contacts(['+91 98765 43210']);
      repo = SafetyRepositoryImpl(
        remote: SafetyRemoteDataSourceImpl(
          networking: net,
          location: _NoLocation(),
          contacts: book,
        ),
      );
    });

    test('reads the profile switches and the hidden-contacts count', () async {
      net.queued.addAll([
        _ok({
          'hidePhotosUntilMatch': true,
          'incognito': false,
          'firstMoveOnly': true,
          'verifiedOnly': false,
        }),
        _ok({'count': 42}),
      ]);
      final s = (await repo.privacy()).getOrElse((_) => throw 'failed');
      expect(s.hasProfile, isTrue);
      expect(s.hidePhotosUntilMatch, isTrue);
      expect(s.firstMoveOnly, isTrue);
      expect(s.incognito, isFalse);
      expect(s.hiddenContacts, 42);
      expect(net.calls.first.endpoint, Endpoints.myProfile);
      expect(net.calls.last.endpoint, Endpoints.safetyHiddenContacts);
    });

    test('no dating profile yet (404) is not an error', () async {
      net.queued.addAll([
        const ErrorResponse(
          errorMessage: 'Create your profile first',
          errorCode: '404',
          data: null,
        ),
        _ok({'count': 0}),
      ]);
      final s = (await repo.privacy()).getOrElse((_) => throw 'failed');
      expect(s.hasProfile, isFalse);
    });

    test('a switch sends only its own field', () async {
      net.response = _ok({'incognito': true});
      final res = await repo.setPrivacySwitch(
        PrivacySwitch.incognito,
        on: true,
      );
      expect(res.isRight(), isTrue);
      expect(net.lastCall.method, 'PATCH');
      expect(net.lastCall.endpoint, Endpoints.myProfilePreferences);
      expect(net.lastCall.data, {'incognito': true});
    });

    test('hide from contacts sends the address book numbers', () async {
      net.response = _ok({'count': 1});
      final res = await repo.hideFromContacts();
      expect(res.getOrElse((_) => -1), 1);
      expect(net.lastCall.method, 'PUT');
      expect(net.lastCall.data, {
        'phones': ['+91 98765 43210'],
      });
    });

    test('declined permission and an empty book are told apart', () async {
      book.numbers = null;
      final denied = await repo.hideFromContacts();
      expect(denied.getLeft().toNullable(), isA<ContactsPermissionFailure>());
      book.numbers = const [];
      final empty = await repo.hideFromContacts();
      expect(empty.getLeft().toNullable(), isA<NoContactsFailure>());
      expect(net.calls, isEmpty);
    });

    test('stop hiding clears the list on the server', () async {
      net.response = _ok({'count': 0});
      final res = await repo.stopHidingFromContacts();
      expect(res.getOrElse((_) => -1), 0);
      expect(net.lastCall.method, 'DELETE');
      expect(net.lastCall.endpoint, Endpoints.safetyHiddenContacts);
    });
  });

  group('PrivacyBloc', () {
    late FakeSafetyRepository repo;
    PrivacyBloc build() => PrivacyBloc(
      getPrivacy: GetPrivacy(repo),
      setPrivacySwitch: SetPrivacySwitch(repo),
      hideFromContacts: HideFromContacts(repo),
      stopHidingFromContacts: StopHidingFromContacts(repo),
    );

    setUp(() => repo = FakeSafetyRepository());

    test('a switch flips at once and is saved', () async {
      final bloc = build()..add(const PrivacyOpened());
      await bloc.stream.firstWhere((s) => s.status == PrivacyStatus.ready);
      bloc.add(
        const PrivacySwitchToggled(
          PrivacySwitch.hidePhotosUntilMatch,
          on: true,
        ),
      );
      final s = await bloc.stream.firstWhere((s) => s.saving.isEmpty);
      expect(s.settings.hidePhotosUntilMatch, isTrue);
      expect(repo.switchesSent, ['hidePhotosUntilMatch=true']);
      await bloc.close();
    });

    test('a refused switch flips back and says why', () async {
      repo.switchFailure = ServerFailure(
        errorCode: 'X',
        message: 'Could not save',
      );
      final bloc = build()..add(const PrivacyOpened());
      await bloc.stream.firstWhere((s) => s.status == PrivacyStatus.ready);
      bloc.add(const PrivacySwitchToggled(PrivacySwitch.incognito, on: true));
      final s = await bloc.stream.firstWhere((s) => s.noticeTick == 1);
      expect(s.settings.incognito, isFalse);
      expect(s.notice, PrivacyNotice.failed);
      expect(s.noticeFailure!.message, 'Could not save');
      await bloc.close();
    });

    test('switches do nothing without a dating profile', () async {
      repo.privacySettings = const PrivacySettings(hasProfile: false);
      final bloc = build()..add(const PrivacyOpened());
      await bloc.stream.firstWhere((s) => s.status == PrivacyStatus.ready);
      bloc.add(const PrivacySwitchToggled(PrivacySwitch.incognito, on: true));
      await Future<void>.delayed(Duration.zero);
      expect(repo.switchesSent, isEmpty);
      await bloc.close();
    });

    test('hide from contacts reports how many, then can be undone', () async {
      final bloc = build()..add(const PrivacyOpened());
      await bloc.stream.firstWhere((s) => s.status == PrivacyStatus.ready);
      bloc.add(const HideFromContactsPressed());
      var s = await bloc.stream.firstWhere((s) => s.noticeTick == 1);
      expect(s.notice, PrivacyNotice.contactsHidden);
      expect(s.settings.hiddenContacts, 2);
      bloc.add(const StopHidingFromContactsPressed());
      s = await bloc.stream.firstWhere((s) => s.noticeTick == 2);
      expect(s.notice, PrivacyNotice.contactsCleared);
      expect(s.settings.hiddenContacts, 0);
      await bloc.close();
    });

    test('declined contacts permission is explained', () async {
      repo.contactsFailure = ContactsPermissionFailure();
      final bloc = build()..add(const PrivacyOpened());
      await bloc.stream.firstWhere((s) => s.status == PrivacyStatus.ready);
      bloc.add(const HideFromContactsPressed());
      final s = await bloc.stream.firstWhere((s) => s.noticeTick == 1);
      expect(s.notice, PrivacyNotice.failed);
      expect(s.noticeFailure, isA<ContactsPermissionFailure>());
      expect(s.contactsBusy, isFalse);
      await bloc.close();
    });
  });

  group('PrivacyPage', () {
    late FakeSafetyRepository repo;
    setUp(() {
      repo = FakeSafetyRepository();
      sl
        ..registerSingleton<SafetyRepository>(repo)
        ..registerSingleton<ExternalActions>(FakeExternalActions());
      registerSafetyFeature();
    });
    tearDown(sl.reset);

    /// English unless [strings] is given.
    Future<void> pump(WidgetTester tester, {AppStrings? strings}) async {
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
          home: const PrivacyPage(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('toggling a switch saves it', (tester) async {
      await pump(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('privacy_switch_incognito')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(repo.switchesSent, ['incognito=true']);
      final sw = tester.widget<Switch>(
        find.byKey(const Key('privacy_switch_incognito')),
      );
      expect(sw.value, isTrue);
    });

    testWidgets('hide from contacts shows the disclosure, then the count', (
      tester,
    ) async {
      await pump(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('privacy_hideContacts')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.byKey(const Key('privacy_contactsDisclosure')),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byKey(const Key('privacy_hideContacts')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('privacy_hideContacts')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      expect(
        find.text(AppStrings.english.safety.hiddenFromNumbers(2)),
        findsOneWidget,
      );
      expect(
        find.text(AppStrings.english.safety.hiddenFromContacts(2)),
        findsOneWidget,
      );
      expect(find.byKey(const Key('privacy_stopHiding')), findsOneWidget);
    });

    testWidgets('declined contacts permission says where to turn it on', (
      tester,
    ) async {
      repo.contactsFailure = ContactsPermissionFailure();
      await pump(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('privacy_hideContacts')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('privacy_hideContacts')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('privacy_hideContacts')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      expect(
        find.text(AppStrings.english.safety.contactsPermissionOff),
        findsOneWidget,
      );
    });

    testWidgets('privacy page in Hinglish', (tester) async {
      final words = AppStrings.hinglish.safety;
      await pump(tester, strings: AppStrings.hinglish);
      expect(tester.takeException(), isNull);
      expect(find.text(words.privacyTitle), findsOneWidget);
      expect(find.text(words.privacyIntro), findsOneWidget);
      expect(find.text(words.hidePhotosTitle), findsOneWidget);
      expect(find.text(words.firstMoveDetail), findsOneWidget);
      // The longer Hinglish copy pushes the contacts card below the fold.
      await tester.scrollUntilVisible(
        find.text(words.allowContactsAndHide),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(words.hideFromContactsTitle), findsOneWidget);
      expect(find.text(words.contactsDisclosure), findsOneWidget);
      expect(find.text(words.allowContactsAndHide), findsOneWidget);
    });

    testWidgets('without a dating profile the switches are off-limits', (
      tester,
    ) async {
      repo.privacySettings = const PrivacySettings(hasProfile: false);
      await pump(tester);
      expect(find.byKey(const Key('privacy_noProfile')), findsOneWidget);
      final sw = tester.widget<Switch>(
        find.byKey(const Key('privacy_switch_verifiedOnly')),
      );
      expect(sw.onChanged, isNull);
    });

    lookTest('safety_privacy', PrivacyPage.new);
  });
}
