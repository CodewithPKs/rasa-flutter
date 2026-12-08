import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/dost/domain/entities/dost_entities.dart';
import 'package:rasa/features/dost/domain/repositories/dost_repository.dart';
import 'package:rasa/features/dost/presentation/bloc/dost_status_bloc.dart';
import 'package:rasa/features/dost/presentation/consent/widgets/dost_consent_sheet.dart';
import 'package:rasa/features/dost/presentation/picker/pages/dost_picker_page.dart';
import 'package:rasa/features/dost/presentation/widgets/dost_home_card.dart';
import 'package:rasa/features/events/domain/entities/event_entities.dart';
import 'package:rasa/features/events/domain/repositories/events_repository.dart';
import 'package:rasa/features/home/presentation/pages/home_tab.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/domain/repositories/location_repository.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/notifications/domain/entities/app_notification.dart';
import 'package:rasa/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:rasa/features/profile/domain/entities/my_profile.dart';
import 'package:rasa/features/profile/domain/repositories/my_profile_repository.dart';
import 'package:rasa/features/profile/domain/usecases/my_profile_usecases.dart';
import 'package:rasa/features/profile/presentation/bloc/my_profile_bloc.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/domain/repositories/saved_repository.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/repositories/spa_repository.dart';
import 'package:rasa/features/spa/domain/usecases/browse_spas.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';
import 'package:rasa/features/stays/domain/entities/stay_entities.dart';
import 'package:rasa/features/stays/domain/repositories/stays_repository.dart';

import '../../../helpers/fake_dost.dart';
import '../../../helpers/fake_safety.dart';
import '../../../helpers/fake_stays.dart';

void main() {
  late FakeDostRepository repo;
  final words = AppStrings.english.dost;

  setUp(() {
    repo = FakeDostRepository();
    sl
      ..registerSingleton<DostRepository>(repo)
      ..registerSingleton<ExternalActions>(FakeExternalActions());
    registerDostFeature();
  });
  tearDown(sl.reset);

  void phoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  /// The card the way Home holds it: the bloc above, the card first. English
  /// unless [strings] is given.
  Future<void> pumpCard(WidgetTester tester, {AppStrings? strings}) async {
    phoneSize(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: strings == null
            ? null
            : (context, child) =>
                  AppStringsScope(strings: strings, child: child!),
        home: Scaffold(
          body: BlocProvider(
            create: (_) =>
                sl<DostStatusBloc>()..add(const DostStatusRequested()),
            child: ListView(
              children: const [DostHomeCard(), Text('Kya scene hai? 😎')],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  group('home card', () {
    testWidgets('shows on top when Dost is on', (tester) async {
      await pumpCard(tester);

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('home_dost')), findsOneWidget);
      expect(find.text(words.homeTitle), findsOneWidget);
      expect(find.text(words.homeSubtitle), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('home_dost'))).dy,
        lessThan(tester.getTopLeft(find.text('Kya scene hai? 😎')).dy),
      );
    });

    testWidgets('hidden when Dost is switched off', (tester) async {
      repo.statusAnswer = const DostStatus(
        enabled: false,
        personas: kDostPersonas,
      );
      await pumpCard(tester);

      expect(find.byKey(const Key('home_dost')), findsNothing);
      expect(find.text('Kya scene hai? 😎'), findsOneWidget);
    });

    testWidgets('hidden quietly when the status fails to load', (tester) async {
      repo.statusFailure = NetworkFailure();
      await pumpCard(tester);

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('home_dost')), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('first tap: the consent sheet, then the picker', (
      tester,
    ) async {
      await pumpCard(tester);

      await tester.tap(find.byKey(const Key('home_dost')));
      await tester.pumpAndSettle();

      expect(find.byType(DostConsentSheet), findsOneWidget);
      expect(find.text(words.consentTitle), findsOneWidget);
      expect(find.text(words.consentIntro), findsOneWidget);
      final points = DostConsentSheet.points(words);
      expect(points, hasLength(5));
      for (final (_, point) in points) {
        expect(find.text(point), findsOneWidget);
      }
      expect(find.text(words.consentIsAi), findsOneWidget);
      expect(find.text(words.consentSentToProvider), findsOneWidget);
      expect(find.text(words.consentNotTherapy), findsOneWidget);
      expect(find.text(words.consentAdultsOnly), findsOneWidget);
      expect(find.text(words.consentAccept), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('dost_consent_ok')));
      await tester.tap(find.byKey(const Key('dost_consent_ok')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(repo.consented, isTrue);
      expect(find.byType(DostPickerPage), findsOneWidget);
      expect(find.text(words.pickerTitle), findsOneWidget);
    });

    testWidgets('in Hinglish: the card, the consent sheet and the picker', (
      tester,
    ) async {
      final hi = AppStrings.hinglish.dost;
      await pumpCard(tester, strings: AppStrings.hinglish);

      expect(tester.takeException(), isNull);
      expect(find.text('Akela feel ho raha hai?'), findsOneWidget);
      expect(find.text('Dost se baat karo — private, 24×7'), findsOneWidget);
      expect(find.text(words.homeTitle), findsNothing);

      await tester.tap(find.byKey(const Key('home_dost')));
      await tester.pumpAndSettle();

      expect(find.byType(DostConsentSheet), findsOneWidget);
      expect(find.text(hi.consentTitle), findsOneWidget);
      expect(find.text(hi.consentIntro), findsOneWidget);
      for (final (_, point) in DostConsentSheet.points(hi)) {
        expect(find.text(point), findsOneWidget);
      }
      // The app's consent words, as they were.
      expect(find.text('Dost ek AI hai, insaan nahi'), findsOneWidget);
      expect(
        find.text('Chats sirf tumhare phone pe save hoti hain'),
        findsOneWidget,
      );
      expect(
        find.text('Reply ke liye messages Sarvam AI (India) ko jaate hain'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Ye therapist nahi hai — mushkil mein Tele-MANAS 14416 (free, 24×7)',
        ),
        findsOneWidget,
      );
      expect(find.text('Sirf 18+'), findsOneWidget);
      expect(find.text(hi.consentAccept), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('dost_consent_ok')));
      await tester.tap(find.byKey(const Key('dost_consent_ok')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(repo.consented, isTrue);
      expect(find.text(hi.pickerTitle), findsOneWidget);
      expect(find.text(hi.pickerNote), findsOneWidget);
    });

    testWidgets('closing the consent sheet stays on Home', (tester) async {
      await pumpCard(tester);

      await tester.tap(find.byKey(const Key('home_dost')));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20)); // outside the sheet
      await tester.pumpAndSettle();

      expect(find.byType(DostConsentSheet), findsNothing);
      expect(find.byType(DostPickerPage), findsNothing);
      expect(repo.consented, isFalse);
    });

    testWidgets('after consent, a tap goes straight to the picker', (
      tester,
    ) async {
      repo.consented = true;
      await pumpCard(tester);

      await tester.tap(find.byKey(const Key('home_dost')));
      await tester.pumpAndSettle();

      expect(find.byType(DostConsentSheet), findsNothing);
      expect(find.byType(DostPickerPage), findsOneWidget);
    });
  });

  group('on the real Home tab', () {
    late LocationBloc location;
    late MyProfileBloc profile;
    late SpaListBloc spas;

    setUp(() {
      sl
        ..registerSingleton<EventsRepository>(_NoEvents())
        ..registerSingleton<StaysRepository>(_NoStays())
        ..registerSingleton<SavedRepository>(_NoSaved())
        ..registerSingleton<NotificationsRepository>(_NoNotifications());
      registerEventsFeature();
      registerStaysFeature();
      registerSavedFeature();
      registerNotificationsFeature();
      final places = _NoPlace();
      location = LocationBloc(
        getSaved: GetSavedLocation(places),
        detect: DetectLocation(places),
        save: SaveLocation(places),
      );
      profile = MyProfileBloc(getMyProfile: GetMyProfile(_NoProfile()));
      spas = SpaListBloc(browseSpas: BrowseSpas(_NoSpas()));
    });
    tearDown(() async {
      await location.close();
      await profile.close();
      await spas.close();
    });

    Future<void> pumpHome(WidgetTester tester) async {
      phoneSize(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: location),
                BlocProvider.value(value: profile),
                BlocProvider.value(value: spas),
                BlocProvider(
                  create: (_) =>
                      sl<DostStatusBloc>()..add(const DostStatusRequested()),
                ),
                BlocProvider(
                  create: (_) => sl<SavedBloc>()..add(const SavedStarted()),
                ),
              ],
              child: HomeTab(onOpenDiscover: () {}, onCompleteProfile: () {}),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> scrollToEnd(WidgetTester tester) => tester.scrollUntilVisible(
      find.byKey(const Key('home_hostBanner')),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('home_forYou')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    testWidgets('the Dost card is on Explore, above the host line', (
      tester,
    ) async {
      await pumpHome(tester);
      expect(find.byKey(const Key('home_bell')), findsOneWidget);
      await scrollToEnd(tester);

      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.byKey(const Key('home_dost'))).dy,
        lessThan(
          tester.getTopLeft(find.byKey(const Key('home_hostBanner'))).dy,
        ),
      );
    });

    testWidgets('with Dost off, Explore builds without it', (tester) async {
      repo.statusAnswer = const DostStatus(enabled: false);
      await pumpHome(tester);
      expect(find.byKey(const Key('home_bell')), findsOneWidget);
      await scrollToEnd(tester);

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('home_dost')), findsNothing);
    });
  });
}

class _NoStays extends FakeStaysRepository {
  @override
  Future<Either<Failure, List<StayCard>>> browse(StaySearch search) async =>
      const Right([]);
}

class _NoSaved implements SavedRepository {
  @override
  Future<Either<Failure, PlaceShelf>> places() async =>
      const Right(PlaceShelf());
  @override
  Future<Either<Failure, PlaceShelf>> toggle(SavedPlace place) => places();
  @override
  Future<Either<Failure, PlaceShelf>> remember(SavedPlace place) => places();
}

class _NoPlace implements LocationRepository {
  @override
  Future<UserLocation?> saved() async => null;
  @override
  Future<Either<Failure, UserLocation>> detect() async =>
      Left(Failure(message: 'no gps'));
  @override
  Future<Either<Failure, UserLocation>> save(UserLocation location) async =>
      Right(location);
}

class _NoProfile implements MyProfileRepository {
  @override
  Future<Either<Failure, MyProfile?>> mine() async => const Right(null);
  @override
  Future<Either<Failure, MyProfile>> save(MyProfile profile) async =>
      Right(profile);
}

class _NoSpas implements SpaRepository {
  @override
  Future<Either<Failure, List<Spa>>> browse({
    String? city,
    String? query,
    double? lng,
    double? lat,
  }) async => const Right([]);
}

class _NoEvents implements EventsRepository {
  @override
  Future<Either<Failure, List<Event>>> browse({
    String? city,
    double? lng,
    double? lat,
  }) async => const Right([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoNotifications implements NotificationsRepository {
  @override
  Future<Either<Failure, NotificationInbox>> inbox() async =>
      const Right(NotificationInbox(items: [], unread: 0));
  @override
  Future<Either<Failure, int>> unreadCount() async => const Right(0);
  @override
  Future<Either<Failure, int>> markRead(String? id) async => const Right(0);
}
