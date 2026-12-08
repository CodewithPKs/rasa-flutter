import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/services/payments/payment_gateway.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/payments/domain/repositories/payment_repository.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';
import 'package:rasa/features/stays/data/models/stay_models.dart';
import 'package:rasa/features/stays/domain/entities/stay_entities.dart';
import 'package:rasa/features/stays/domain/repositories/stays_repository.dart';
import 'package:rasa/features/stays/domain/usecases/stays_usecases.dart';
import 'package:rasa/features/stays/presentation/browse/pages/stays_page.dart';
import 'package:rasa/features/stays/presentation/detail/bloc/stay_detail_bloc.dart';
import 'package:rasa/features/stays/presentation/detail/pages/stay_detail_page.dart';
import 'package:rasa/features/stays/presentation/host/bloc/host_home_bloc.dart';
import 'package:rasa/features/stays/presentation/host/pages/host_home_page.dart';
import 'package:rasa/features/stays/presentation/host_editor/bloc/listing_editor_bloc.dart';
import 'package:rasa/features/stays/presentation/host_editor/pages/listing_editor_page.dart';
import 'package:rasa/features/stays/presentation/trips/bloc/trips_bloc.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trip_detail_page.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trips_page.dart';
import 'package:rasa/features/stays/presentation/widgets/stay_format.dart';
import 'package:rasa/features/stays/presentation/widgets/stay_words.dart';
import 'package:rasa/features/stays/presentation/widgets/stays_failure_message.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/domain/repositories/reviews_repository.dart';

import '../../helpers/fake_payment_gateway.dart';
import '../../helpers/fake_safety.dart';
import '../../helpers/fake_stays.dart';
import '../../helpers/fake_reviews.dart';

void main() {
  group('formatting', () {
    test('rupees with Indian grouping, no paise', () {
      expect(inr(336000), '₹3,360');
      expect(inr(12345600), '₹1,23,456');
    });
    test('ranges count nights', () {
      expect(nightsBetween('2030-01-10', '2030-01-12'), 2);
      expect(
        AppStrings.english.stays.stayRange('2030-01-10', '2030-01-12'),
        endsWith('2 nights'),
      );
      expect(
        AppStrings.english.stays.stayRange('2030-01-10', '2030-01-11'),
        endsWith('1 night'),
      );
      expect(
        AppStrings.hinglish.stays.stayRange('2030-01-10', '2030-01-12'),
        endsWith('2 raat'),
      );
      expect(clock12('14:00'), '2 pm');
      expect(AppStrings.english.stays.distanceAway(1800), '1.8 km away');
      expect(AppStrings.hinglish.stays.distanceAway(640), '650 m door');
    });
  });

  group('words', () {
    test('every status, kind and policy has words in both languages', () {
      for (final words in [
        AppStrings.english.stays,
        AppStrings.hinglish.stays,
      ]) {
        for (final s in TripStatus.values) {
          expect(words.tripStatus(s), isNotEmpty);
        }
        for (final s in StayListingStatus.values) {
          expect(words.listingStatus(s), isNotEmpty);
        }
        for (final k in StayKind.values) {
          expect(words.kind(k), isNotEmpty);
        }
        for (final p in CancellationPolicyKind.values) {
          expect(words.policyName(p), isNotEmpty);
          expect(words.policyLine(p), isNotEmpty);
        }
      }
      expect(
        AppStrings.english.stays.tripStatus(TripStatus.declined),
        'Host declined — refunded',
      );
      expect(
        AppStrings.hinglish.stays.tripStatus(TripStatus.confirmed),
        'Confirm ho gaya',
      );
    });

    test('amenities keep their saved value; known ones are translated', () {
      expect(StayAmenity.parse('Hot water'), StayAmenity.hotWater);
      expect(AppStrings.english.stays.amenityNamed('Hot water'), 'Hot water');
      expect(
        AppStrings.hinglish.stays.amenityNamed('Hot water'),
        'Garam paani',
      );
      expect(AppStrings.hinglish.stays.amenityNamed('Jacuzzi'), 'Jacuzzi');
    });

    test('counts are plural in English', () {
      final en = AppStrings.english.stays;
      expect(en.guestCount(1), '1 guest');
      expect(en.guestCount(3), '3 guests');
      expect(en.bookingCount(2), '2 bookings');
      expect(AppStrings.hinglish.stays.guestCount(3), '3 guest');
    });

    test('a failure shows the server’s words, or the app’s own', () {
      final en = AppStrings.english;
      final hi = AppStrings.hinglish;
      expect(
        staysFailureMessage(
          en,
          ServerFailure(errorCode: 'X', message: 'Dates are no longer free'),
          fallback: 'fallback',
        ),
        'Dates are no longer free',
      );
      expect(
        staysFailureMessage(hi, NetworkFailure(), fallback: 'fallback'),
        hi.common.noInternet,
      );
      expect(
        staysFailureMessage(
          en,
          ServerFailure(errorCode: 'INVALID_RESPONSE', message: ''),
          fallback: 'fallback',
        ),
        en.common.somethingBroke,
      );
      expect(staysFailureMessage(en, null, fallback: 'fallback'), 'fallback');
    });
  });

  group('models round-trip', () {
    test('a browse card', () {
      final json = StayCardModel(kTestStay).toJson();
      expect(StayCardModel.fromJson(json).toEntity(), kTestStay);
    });

    test('a detail with rules, host and taken nights', () {
      const d = StayDetail(
        card: kTestStay,
        rules: StayRules(coupleFriendly: true, checkInFrom: '14:00'),
        host: StayHost(firstName: 'Meera', idVerified: true),
        unavailable: [NightRange(from: '2030-01-01', to: '2030-01-03')],
      );
      final json = StayDetailModel(d).toJson();
      expect(StayDetailModel.fromJson(json).toEntity(), d);
    });

    test('a confirmed trip keeps its address, code and host phone', () {
      final t = testTrip();
      final again = TripModel.fromJson(TripModel(t).toJson()).toEntity();
      expect(again.addressLine, 'House 12, E-4');
      expect(again.checkInCode, '4821');
      expect(again.host?.phone, '919876543210');
      expect(again.status, TripStatus.confirmed);
    });

    test('a host listing parses the GeoJSON point', () {
      final l = HostListingModel.fromJson(const {
        '_id': 'l9',
        'status': 'flagged',
        'moderationNote': 'Being checked',
        'title': 'Flat',
        'city': 'Indore',
        'area': 'Vijay Nagar',
        'addressLine': 'B-2',
        'location': {
          'type': 'Point',
          'coordinates': [75.89, 22.75],
        },
        'pricePerNightMinor': 99900,
        'cancellationPolicy': 'strict',
        'blockedDates': [
          {'from': '2030-02-01', 'to': '2030-02-03'},
        ],
      }).toEntity();
      expect(l.status, StayListingStatus.flagged);
      expect(l.draft.lat, 22.75);
      expect(l.draft.lng, 75.89);
      expect(l.draft.cancellationPolicy, CancellationPolicyKind.strict);
      expect(l.blockedDates.single.to, '2030-02-03');
    });

    test('the save body is flat lat/lng, as the server wants', () {
      const draft = StayDraft(title: 'T', lat: 1.5, lng: 2.5);
      final body = StayDraftModel(draft).toJson();
      expect(body['lat'], 1.5);
      expect(body['lng'], 2.5);
      expect(body['rules'], isA<Map<String, dynamic>>());
    });

    test('a draft lists what is still missing', () {
      expect(const StayDraft().missing, contains(StayDraftGap.address));
      expect(
        AppStrings.english.stays.addMissing(const StayDraft().missing),
        startsWith('Add a title, the city'),
      );
      expect(
        AppStrings.hinglish.stays.addMissing(const [StayDraftGap.city]),
        'Pehle city add karo',
      );
      expect(
        const StayDraft(
          title: 'Nice flat',
          city: 'Pune',
          area: 'Baner',
          addressLine: 'A-1',
          lat: 1,
          lng: 2,
          pricePerNightMinor: 100000,
        ).missing,
        isEmpty,
      );
    });
  });

  group('booking', () {
    late FakeStaysRepository repo;
    late FakeDevPayments payments;
    StayDetailBloc build() => StayDetailBloc(
      getDetail: GetStayDetail(repo),
      quoteStay: QuoteStay(repo),
      bookStay: BookStay(repo),
      getTrip: GetTrip(repo),
      paymentFlow: PaymentFlow(
        repository: payments,
        gateway: FakePaymentGateway(),
      ),
    );

    setUp(() {
      repo = FakeStaysRepository();
      payments = FakeDevPayments();
    });

    test('dates → quote → reserve → paid → the confirmed trip opens', () async {
      final bloc = build()..add(const StayDetailOpened('s1'));
      await bloc.stream.firstWhere((s) => s.status == StayDetailStatus.ready);
      bloc.add(const StayDatesPicked('2030-01-10', '2030-01-12'));
      final quoted = await bloc.stream.firstWhere((s) => s.quote != null);
      expect(quoted.canReserve, isTrue);
      bloc.add(const StayReservePressed());
      final done = await bloc.stream.firstWhere((s) => s.bookedTrip != null);
      expect(done.bookedTrip!.status, TripStatus.confirmed);
      expect(repo.booked.single, 's1:2030-01-10:2030-01-12:2');
      expect(payments.paid.single, 'stay_booking:t1');
      await bloc.close();
    });

    test('an unverified guest is sent to verify, nothing is charged', () async {
      repo.bookFailure = ServerFailure(
        errorCode: 'VERIFY_REQUIRED',
        message: 'Verify first',
      );
      final bloc = build()..add(const StayDetailOpened('s1'));
      await bloc.stream.firstWhere((s) => s.status == StayDetailStatus.ready);
      bloc
        ..add(const StayDatesPicked('2030-01-10', '2030-01-12'))
        ..add(const StayReservePressed());
      final s = await bloc.stream.firstWhere((s) => s.verifyTick == 1);
      expect(s.reserving, isFalse);
      expect(payments.paid, isEmpty);
      await bloc.close();
    });
  });

  group('hosting', () {
    test('a listing needs the basics, then saves and publishes', () async {
      final repo = FakeStaysRepository();
      final bloc = ListingEditorBloc(
        saveListing: SaveListing(repo),
        publishListing: PublishListing(repo),
        uploadPhoto: UploadStayPhoto(repo),
        currentPosition: GetCurrentPosition(repo),
        setBlockedDates: SetBlockedDates(repo),
      )..add(const EditorStarted());
      bloc.add(const EditorPublishPressed());
      var s = await bloc.stream.firstWhere((s) => s.tick == 1);
      expect(s.notice, ListingEditorNotice.missingDetails);
      expect(s.draft.missing.first, StayDraftGap.title);

      bloc
        ..add(
          const DraftChanged(
            StayDraft(
              title: 'Sunny room',
              city: 'Bhopal',
              area: 'Arera Colony',
              addressLine: 'House 12',
              pricePerNightMinor: 150000,
            ),
          ),
        )
        ..add(const UseMyLocationPressed())
        ..add(const PhotoPicked([1, 2, 3], 'image/jpeg'));
      s = await bloc.stream.firstWhere(
        (s) => s.pinnedByGps && s.draft.photos.isNotEmpty,
      );
      expect(s.draft.lat, 23.2105);

      bloc.add(const EditorPublishPressed());
      s = await bloc.stream.firstWhere((s) => s.savedTick == 1);
      expect(s.status, StayListingStatus.live);
      expect(s.stayId, 'new1');
      expect(s.notice, ListingEditorNotice.live);
      await bloc.close();
    });

    test('publishing before verification points to verify', () async {
      final repo = FakeStaysRepository()
        ..publishFailure = ServerFailure(
          errorCode: 'HOST_VERIFY_REQUIRED',
          message: 'Verify first',
        );
      final bloc = ListingEditorBloc(
        saveListing: SaveListing(repo),
        publishListing: PublishListing(repo),
        uploadPhoto: UploadStayPhoto(repo),
        currentPosition: GetCurrentPosition(repo),
        setBlockedDates: SetBlockedDates(repo),
      )..add(EditorStarted(listing: repo.listings.first));
      bloc.add(const EditorPublishPressed());
      final s = await bloc.stream.firstWhere((s) => s.verifyTick == 1);
      expect(s.status, StayListingStatus.draft);
      expect(s.notice, ListingEditorNotice.failed);
      expect(s.noticeFailure?.message, 'Verify first');
      await bloc.close();
    });

    test('accepting a request confirms it', () async {
      final repo = FakeStaysRepository();
      final bloc = HostHomeBloc(
        getStatus: GetHostStatus(repo),
        getListings: GetMyListings(repo),
        getBookings: GetHostBookings(repo),
        getEarnings: GetHostEarnings(repo),
        setPaused: SetListingPaused(repo),
        publish: PublishListing(repo),
        accept: AcceptBooking(repo),
        decline: DeclineBooking(repo),
        checkIn: CheckInGuest(repo),
        cancelAsHost: CancelAsHost(repo),
        setPayout: SetHostPayout(repo),
        actions: FakeExternalActions(),
      )..add(const HostHomeOpened());
      final ready = await bloc.stream.firstWhere(
        (s) => s.status == HostHomeStatus.ready,
      );
      expect(ready.requests.single.id, 'b1');
      bloc.add(const HostBookingAccepted('b1'));
      final s = await bloc.stream.firstWhere((s) => s.requests.isEmpty);
      expect(s.upcoming.single.status, TripStatus.confirmed);
      expect(repo.accepted.single, 'b1');
      expect(s.notice, HostHomeNotice.accepted);
      await bloc.close();
    });

    test('saving a UPI ID updates the host status', () async {
      final repo = FakeStaysRepository();
      final bloc = HostHomeBloc(
        getStatus: GetHostStatus(repo),
        getListings: GetMyListings(repo),
        getBookings: GetHostBookings(repo),
        getEarnings: GetHostEarnings(repo),
        setPaused: SetListingPaused(repo),
        publish: PublishListing(repo),
        accept: AcceptBooking(repo),
        decline: DeclineBooking(repo),
        checkIn: CheckInGuest(repo),
        cancelAsHost: CancelAsHost(repo),
        setPayout: SetHostPayout(repo),
        actions: FakeExternalActions(),
      )..add(const HostHomeOpened());
      await bloc.stream.firstWhere((s) => s.status == HostHomeStatus.ready);
      bloc.add(
        const HostPayoutSaved(
          HostPayout(upiId: 'Priya@OkAxis', accountName: 'Priya Sharma'),
        ),
      );
      final s = await bloc.stream.firstWhere((s) => s.tick == 1);
      expect(s.hostStatus.payout.upiId, 'priya@okaxis');
      expect(s.notice, HostHomeNotice.payoutSaved);
      expect(s.busyId, isNull);
      await bloc.close();
    });

    test('UPI IDs are checked like the server does', () {
      expect(HostPayout.validUpi('priya.s@okaxis'), isTrue);
      expect(HostPayout.validUpi('98765-43210@ybl'), isTrue);
      expect(HostPayout.validUpi('priya'), isFalse);
      expect(HostPayout.validUpi('priya@'), isFalse);
      expect(HostPayout.validUpi('p@ok1'), isFalse);
    });

    test('host status keeps the payout through JSON', () {
      const json = {
        'selfieVerified': true,
        'idVerified': true,
        'canPublish': true,
        'listings': 2,
        'payout': {'upiId': 'priya@okaxis', 'accountName': 'Priya Sharma'},
      };
      final e = HostStatusModel.fromJson(json).toEntity();
      expect(e.payout.isSet, isTrue);
      expect(HostStatusModel.fromEntity(e).toJson(), json);
    });
  });

  group('trips', () {
    TripsBloc build(FakeStaysRepository repo, FakeExternalActions actions) =>
        TripsBloc(
          getTrips: GetTrips(repo),
          getTrip: GetTrip(repo),
          cancelTrip: CancelTrip(repo),
          actions: actions,
        );

    test('cancelling emits a notice code; the page words it', () async {
      final repo = FakeStaysRepository();
      final bloc = build(repo, FakeExternalActions())
        ..add(const TripOpened('t1'));
      await bloc.stream.firstWhere(
        (s) => s.status == TripsStatus.ready && s.trip != null,
      );
      bloc.add(const TripCancelPressed('Cancelled in the app'));
      final s = await bloc.stream.firstWhere((s) => s.tick == 1);
      expect(s.notice, TripsNotice.cancelled);
      expect(s.trip!.status, TripStatus.cancelledByGuest);
      expect(s.busy, isFalse);
      await bloc.close();
    });

    test('a dialer that won’t open is a notice', () async {
      final repo = FakeStaysRepository();
      final actions = FakeExternalActions()..ok = false;
      final bloc = build(repo, actions)..add(const TripOpened('t1'));
      await bloc.stream.firstWhere(
        (s) => s.status == TripsStatus.ready && s.trip != null,
      );
      bloc.add(const TripCallHostPressed());
      final s = await bloc.stream.firstWhere((s) => s.tick == 1);
      expect(s.notice, TripsNotice.dialerFailed);
      expect(actions.calls.single, '+919876543210');
      await bloc.close();
    });
  });

  group('pages build', () {
    late FakeStaysRepository repo;
    late LocationBloc location;

    setUp(() {
      repo = FakeStaysRepository();
      final locRepo = FakeLocationRepository();
      location = LocationBloc(
        getSaved: GetSavedLocation(locRepo),
        detect: DetectLocation(locRepo),
        save: SaveLocation(locRepo),
      );
      sl
        ..registerSingleton<StaysRepository>(repo)
        ..registerSingleton<PaymentRepository>(FakeDevPayments())
        ..registerSingleton<PaymentGateway>(FakePaymentGateway())
        ..registerSingleton<ExternalActions>(FakeExternalActions())
        ..registerLazySingleton(
          () => PaymentFlow(repository: sl(), gateway: sl()),
        );
      registerStaysFeature();
      sl.registerSingleton<ReviewsRepository>(FakeReviewsRepository());
      registerReviewsFeature();
    });
    tearDown(() async {
      await location.close();
      await sl.reset();
    });

    /// English unless [strings] says otherwise, like the app.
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
          // As in `App`: every route, sheet and dialog in one language.
          builder: strings == null
              ? null
              : (context, child) =>
                    AppStringsScope(strings: strings, child: child!),
          home: BlocProvider.value(value: location, child: page),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('stays list shows a home with its price', (tester) async {
      await pump(tester, const StaysPage());
      expect(tester.takeException(), isNull);
      expect(find.text('Sunny room near the lake'), findsOneWidget);
      expect(find.byKey(const Key('stays_hostCta')), findsOneWidget);
      expect(find.text(AppStrings.english.stays.myTrips), findsOneWidget);
    });

    testWidgets('stays list speaks Hinglish when the user picks it', (
      tester,
    ) async {
      await pump(tester, const StaysPage(), strings: AppStrings.hinglish);
      expect(tester.takeException(), isNull);
      final hi = AppStrings.hinglish.stays;
      expect(find.text(hi.myTrips), findsOneWidget);
      expect(find.text(hi.anyDates), findsOneWidget);
      expect(find.text(hi.hostYourHome), findsOneWidget);
      expect(find.text(hi.pricePerNight('₹1,500')), findsOneWidget);
      expect(find.text('Sunny room near the lake'), findsOneWidget);
      expect(find.text(AppStrings.english.stays.myTrips), findsNothing);
    });

    testWidgets('stay detail shows host badges and the reserve bar', (
      tester,
    ) async {
      await pump(
        tester,
        const StayDetailPage(
          stayId: 's1',
          checkIn: '2030-01-10',
          checkOut: '2030-01-12',
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      final en = AppStrings.english.stays;
      expect(find.text(en.hostedBy('Meera')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(StickyActionBar),
          matching: find.text('₹3,360'),
        ),
        findsOneWidget,
      );
      expect(find.text(en.totalFor(2)), findsOneWidget);
      expect(find.text(en.reserve), findsOneWidget);
      expect(find.byKey(const Key('stay_reserve')), findsOneWidget);
    });

    testWidgets('trips list and a confirmed trip with its code', (
      tester,
    ) async {
      await pump(tester, const TripsPage());
      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.english.stays.upcoming), findsOneWidget);

      await pump(tester, TripDetailPage(tripId: 't1', initial: testTrip()));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('trip_code')), findsOneWidget);
      expect(find.byKey(const Key('trip_address')), findsOneWidget);
    });

    testWidgets('a trip speaks Hinglish when the user picks it', (
      tester,
    ) async {
      await pump(
        tester,
        TripDetailPage(tripId: 't1', initial: testTrip()),
        strings: AppStrings.hinglish,
      );
      expect(tester.takeException(), isNull);
      final hi = AppStrings.hinglish.stays;
      expect(find.text(hi.yourStay), findsOneWidget);
      expect(find.text(hi.tripStatus(TripStatus.confirmed)), findsOneWidget);
      expect(find.text(hi.yourCheckInCode), findsOneWidget);
      expect(find.text(hi.bookingCode('ST-123456')), findsOneWidget);
    });

    testWidgets('the longest status fits, in Hinglish too', (tester) async {
      final expired = testTrip(status: TripStatus.expired);
      final hi = AppStrings.hinglish.stays;
      repo
        ..tripsAnswer = [expired]
        ..tripAnswer = expired;

      await pump(tester, const TripsPage(), strings: AppStrings.hinglish);
      expect(tester.takeException(), isNull);
      expect(find.text(hi.tripStatus(TripStatus.expired)), findsOneWidget);

      await pump(
        tester,
        TripDetailPage(tripId: 't1', initial: expired),
        strings: AppStrings.hinglish,
      );
      expect(tester.takeException(), isNull);
      expect(find.text(hi.tripStatus(TripStatus.expired)), findsOneWidget);
    });

    testWidgets('host home lists requests and listings', (tester) async {
      await pump(tester, const HostHomePage());
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('host_accept_b1')), findsOneWidget);
      expect(find.byKey(const Key('host_listing_l1')), findsOneWidget);
      expect(find.byKey(const Key('host_verifySteps')), findsNothing);
    });

    testWidgets('accepting a request says so in a snackbar', (tester) async {
      await pump(tester, const HostHomePage());
      await tester.ensureVisible(find.byKey(const Key('host_accept_b1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('host_accept_b1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      expect(
        find.text(AppStrings.english.stays.bookingAccepted),
        findsOneWidget,
      );
    });

    testWidgets('a host adds a UPI ID from the payout card', (tester) async {
      await pump(tester, const HostHomePage());
      expect(
        find.text(AppStrings.english.stays.addUpiToGetPaid),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('host_payoutEdit')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('host_payoutUpiField')),
          matching: find.byType(EditableText),
        ),
        'priya@okaxis',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('host_payoutNameField')),
          matching: find.byType(EditableText),
        ),
        'Priya Sharma',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('host_payoutSave')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(repo.payoutsSent.single.upiId, 'priya@okaxis');
      expect(
        find.text(AppStrings.english.stays.paidTo('priya@okaxis')),
        findsOneWidget,
      );
    });

    testWidgets('a finished trip offers a review, then shows it hidden', (
      tester,
    ) async {
      final done = Trip(
        id: 't1',
        code: 'ST-123456',
        status: TripStatus.completed,
        checkIn: '2026-11-28',
        checkOut: '2026-11-30',
        price: kTestPrice,
        stayTitle: 'Sunny room near the lake',
        review: StayReviewState(
          canReview: true,
          openUntil: DateTime(2026, 12, 14),
        ),
      );
      repo.tripAnswer = done;
      await pump(tester, TripDetailPage(tripId: 't1', initial: done));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.scrollUntilVisible(
        find.byKey(const Key('trip_rate')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('trip_rate')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rate_star_5')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('rate_submit')));
      await tester.tap(find.byKey(const Key('rate_submit')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.text(AppStrings.english.stays.reviewShowsAfterHost('14 Dec')),
        findsOneWidget,
      );
    });

    testWidgets('the host sees a guest’s rating and past guests to review', (
      tester,
    ) async {
      repo.bookings = [
        ...repo.bookings,
        HostBooking(
          id: 'b2',
          code: 'ST-222222',
          status: TripStatus.completed,
          checkIn: '2026-11-28',
          checkOut: '2026-11-30',
          stayTitle: 'My flat',
          guestFirstName: 'Riya',
          guestRatingAvg: 4.5,
          guestRatingCount: 2,
          review: StayReviewState(
            canReview: true,
            openUntil: DateTime(2026, 12, 14),
          ),
        ),
      ];
      await pump(tester, const HostHomePage());
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      expect(
        find.text(AppStrings.english.stays.newGuestNoReviews),
        findsOneWidget,
        reason: 'the request from Aman',
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('host_review_b2')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('host_past_b2')), findsOneWidget);
    });

    testWidgets('an unverified host sees the two steps', (tester) async {
      repo.status = const HostStatus();
      await pump(tester, const HostHomePage());
      expect(find.byKey(const Key('host_verifySteps')), findsOneWidget);
    });

    testWidgets('the listing editor builds every section', (tester) async {
      await pump(tester, ListingEditorPage(listing: repo.listings.first));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('editor_title')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('editor_noCameras')),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('editor_blockDates')), findsOneWidget);
    });
  });
}
