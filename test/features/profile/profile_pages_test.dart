import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/appearance/domain/entities/app_appearance.dart';
import 'package:rasa/features/appearance/domain/repositories/appearance_repository.dart';
import 'package:rasa/features/appearance/domain/usecases/appearance_usecases.dart';
import 'package:rasa/features/appearance/presentation/bloc/appearance_bloc.dart';
import 'package:rasa/features/appearance/presentation/widgets/appearance_sheet.dart';
import 'package:rasa/features/auth/domain/usecases/request_otp.dart';
import 'package:rasa/features/auth/domain/usecases/restore_session.dart';
import 'package:rasa/features/auth/domain/usecases/sign_out.dart';
import 'package:rasa/features/auth/domain/usecases/verify_otp.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/domain/repositories/location_repository.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/profile/domain/entities/my_profile.dart';
import 'package:rasa/features/profile/domain/failures/profile_failures.dart';
import 'package:rasa/features/profile/domain/repositories/my_profile_repository.dart';
import 'package:rasa/features/profile/domain/repositories/profile_media_repository.dart';
import 'package:rasa/features/profile/domain/usecases/my_profile_usecases.dart';
import 'package:rasa/features/profile/domain/usecases/upload_profile_photo.dart';
import 'package:rasa/features/profile/presentation/bloc/my_profile_bloc.dart';
import 'package:rasa/features/profile/presentation/builder/bloc/profile_builder_bloc.dart';
import 'package:rasa/features/profile/presentation/builder/builder_catalogue.dart';
import 'package:rasa/features/profile/presentation/builder/pages/profile_builder_page.dart';
import 'package:rasa/features/profile/presentation/builder/utils/profile_failure_message.dart';
import 'package:rasa/features/profile/presentation/pages/me_tab.dart';
import 'package:rasa/features/profile/presentation/widgets/profile_gaps.dart';
import 'package:rasa/features/saved/presentation/pages/saved_page.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_saved.dart';
import 'look.dart';

class _Profiles implements MyProfileRepository {
  _Profiles(this.me);
  MyProfile? me;
  Failure? failure;
  final List<MyProfile> saved = [];

  @override
  Future<Either<Failure, MyProfile?>> mine() async =>
      failure == null ? Right(me) : Left(failure!);

  @override
  Future<Either<Failure, MyProfile>> save(MyProfile profile) async {
    saved.add(profile);
    return Right(profile);
  }
}

class _Media implements ProfileMediaRepository {
  @override
  Future<Either<Failure, String>> uploadProfilePhoto({
    required List<int> bytes,
    required String contentType,
  }) async => const Right('https://img/new.jpg');
}

class _Locations implements LocationRepository {
  _Locations(this.stored);
  final UserLocation? stored;

  @override
  Future<UserLocation?> saved() async => stored;

  @override
  Future<Either<Failure, UserLocation>> detect() async =>
      Right(UserLocation.fromGps(22.75, 75.89));

  @override
  Future<Either<Failure, UserLocation>> save(UserLocation location) async =>
      Right(location);
}

final _adult = DateTime(DateTime.now().year - 24, 1, 1);

/// Complete for Discover (80%), no prompt yet.
final _complete = MyProfile(
  name: 'Kavya',
  dob: _adult,
  gender: 'female',
  photos: const ['https://img.example.com/kavya.jpg'],
  bio: 'Chai > coffee',
  interests: const ['Cafés', 'Music', 'Books'],
);

/// Everything filled in.
final _finished = MyProfile(
  name: 'Kavya',
  dob: _adult,
  gender: 'female',
  photos: const [
    'https://img.example.com/kavya.jpg',
    'https://img.example.com/2.jpg',
  ],
  bio: 'Chai > coffee',
  interests: const ['Cafés', 'Music', 'Books'],
  prompts: const [
    PromptAnswer(question: 'Mera perfect Sunday…', answer: 'Poha, then a nap'),
  ],
);

class _Looks implements AppearanceRepository {
  AppAppearance saved = AppAppearance.system;

  @override
  Future<Either<Failure, AppAppearance>> current() async => Right(saved);

  @override
  Future<Either<Failure, Unit>> save(AppAppearance a) async {
    saved = a;
    return const Right(unit);
  }
}

void main() {
  late _Profiles profiles;

  setUp(() {
    profiles = _Profiles(null);
    sl
      ..registerSingleton<MyProfileRepository>(profiles)
      ..registerSingleton<ProfileMediaRepository>(_Media());
    registerProfileFeature();
  });
  tearDown(sl.reset);

  void phoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  /// The words in the MaterialApp builder, the way `App` puts them.
  Widget app(Widget home, AppStrings? strings) => MaterialApp(
    theme: AppTheme.dark,
    builder: (context, child) =>
        AppStringsScope(strings: strings ?? AppStrings.english, child: child!),
    home: home,
  );

  group('Me tab', () {
    /// The app-wide blocs the tab reads, made inside the test so their work
    /// runs on the test's clock.
    Widget withBlocs(
      Widget child, {
      UserLocation? location,
      bool signedIn = false,
      AppearanceBloc? appearance,
    }) {
      final auth = FakeAuthRepository()
        ..restoreResult = Right(
          signedIn ? FakeAuthRepository.sampleUser : null,
        );
      final places = _Locations(location);
      return MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AuthBloc(
              requestOtp: RequestOtp(auth),
              verifyOtp: VerifyOtp(auth),
              restoreSession: RestoreSession(auth),
              signOut: SignOut(auth),
            )..add(const AuthStatusRequested()),
          ),
          BlocProvider(
            create: (_) => LocationBloc(
              getSaved: GetSavedLocation(places),
              detect: DetectLocation(places),
              save: SaveLocation(places),
            )..add(const LocationStarted()),
          ),
          BlocProvider(
            create: (_) =>
                MyProfileBloc(getMyProfile: GetMyProfile(profiles))
                  ..add(const MyProfileRequested()),
          ),
          if (appearance != null) BlocProvider.value(value: appearance),
          BlocProvider(create: (_) => FakeSavedRepository().bloc()),
        ],
        child: child,
      );
    }

    Future<void> pumpMe(
      WidgetTester tester, {
      AppStrings? strings,
      UserLocation? location,
      bool signedIn = false,
      AppearanceBloc? appearance,
    }) async {
      phoneSize(tester);
      await tester.pumpWidget(
        withBlocs(
          app(Scaffold(body: MeTab(onEditProfile: () {})), strings),
          location: location,
          signedIn: signedIn,
          appearance: appearance,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('speaks Hinglish when the user picked it', (tester) async {
      await pumpMe(
        tester,
        strings: AppStrings.hinglish,
        location: UserLocation.fromGps(22.75, 75.89),
      );

      expect(tester.takeException(), isNull);
      // The title, as there is no name yet.
      expect(find.text('Tera profile'), findsOneWidget);
      expect(find.text('Tere paas · Indore'), findsOneWidget);
      expect(find.text('Phone verified hai'), findsOneWidget);
      expect(find.text('Profile 0% done'), findsOneWidget);
      expect(
        find.text(
          'Discover unlock karne ke liye: Naam, birthday, gender · '
          'Kam se kam 1 pic · Chhota sa bio · 3 vibes',
        ),
        findsOneWidget,
      );
      expect(find.text('Complete kar'), findsOneWidget);
      expect(find.text('Profile edit karo'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Plus le, sirf ₹49'), 200);

      // The Location row says where you browse from, like the header.
      await tester.scrollUntilVisible(
        find.byKey(const Key('me_location')),
        200,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('me_location')),
          matching: find.text('Tere paas · Indore'),
        ),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(find.text('Bhasha'), 200);

      await tester.scrollUntilVisible(find.text('Log out karo'), 200);
      expect(find.text('Log out karo'), findsOneWidget);
    });

    testWidgets('English by default, with a live profile', (tester) async {
      profiles.me = _complete;
      await pumpMe(
        tester,
        location: UserLocation.ofCity(cityNamed('Bhopal')!),
        signedIn: true,
      );
      final words = AppStrings.english.profile;

      expect(find.text('Kavya, 24'), findsOneWidget);
      expect(find.text('Bhopal'), findsOneWidget);
      expect(find.text(words.profileLive), findsOneWidget);
      expect(find.text(words.liveAddPrompt), findsOneWidget);
      expect(find.text(words.polishProfile), findsOneWidget);
      expect(find.text(words.editProfile), findsOneWidget);

      await tester.scrollUntilVisible(find.text(words.safetyCenter), 200);
      await tester.scrollUntilVisible(find.text(words.location), 200);
      expect(
        find.descendant(
          of: find.byKey(const Key('me_location')),
          matching: find.text('Bhopal'),
        ),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(find.text(words.logOut), 200);
    });

    testWidgets('no name yet: the phone number is the title', (tester) async {
      await pumpMe(tester, signedIn: true);

      expect(find.text('+919425876738'), findsOneWidget);
      expect(
        find.text(AppStrings.english.profile.profilePercentDone(0)),
        findsOneWidget,
      );
    });

    testWidgets('a finished profile has nothing left to complete', (
      tester,
    ) async {
      profiles.me = _finished;
      await pumpMe(tester);
      expect(profiles.me!.completion, 100);
      expect(find.text('Kavya, 24'), findsOneWidget);
      expect(find.byKey(const Key('me_completion')), findsNothing);
    });

    testWidgets('the profile did not load: says so, and retry loads it', (
      tester,
    ) async {
      profiles
        ..me = _complete
        ..failure = NetworkFailure();
      await pumpMe(tester);
      expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);
      expect(find.byKey(const Key('me_completion')), findsNothing);

      profiles.failure = null;
      await tester.tap(find.byKey(const Key('me_retry')));
      await tester.pumpAndSettle();
      expect(find.text('Kavya, 24'), findsOneWidget);
      expect(find.byKey(const Key('me_retry')), findsNothing);
    });

    testWidgets('the Appearance row shows the look and opens the sheet', (
      tester,
    ) async {
      final looks = _Looks();
      final bloc = AppearanceBloc(
        getAppearance: GetAppearance(looks),
        setAppearance: SetAppearance(looks),
      );
      addTearDown(bloc.close);
      await pumpMe(tester, appearance: bloc);
      final words = AppStrings.english.appearance;
      final row = find.byKey(const Key('me_appearance'));
      await tester.scrollUntilVisible(row, 200);
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      Finder inRow(String code) =>
          find.descendant(of: row, matching: find.text(words.nameOf(code)));
      expect(inRow('dark'), findsOneWidget);

      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(AppearanceSheet.optionKey(AppAppearance.light)),
      );
      await tester.pumpAndSettle();
      expect(looks.saved, AppAppearance.light);
      expect(inRow('light'), findsOneWidget);
    });

    testWidgets('the Saved row opens the saved places', (tester) async {
      await pumpMe(tester);
      final row = find.byKey(const Key('me_saved'));
      await tester.scrollUntilVisible(row, 200);
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(SavedPage), findsOneWidget);
    });

    testWidgets('logging out is the last thing on the page', (tester) async {
      await pumpMe(tester, signedIn: true);
      final button = find.byKey(const Key('me_signOut'));
      await tester.scrollUntilVisible(button, 200);
      await tester.pumpAndSettle();
      final auth = tester.element(button).read<AuthBloc>();
      expect(auth.state.user, isNotNull);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(auth.state.user, isNull);
    });

    late AppearanceBloc looks;
    setUp(() {
      final repo = _Looks();
      looks = AppearanceBloc(
        getAppearance: GetAppearance(repo),
        setAppearance: SetAppearance(repo),
      );
    });
    tearDown(() => looks.close());
    Widget page() => Scaffold(
      body: SafeArea(bottom: false, child: MeTab(onEditProfile: () {})),
    );
    Widget wrap(Widget app) => withBlocs(
      app,
      location: UserLocation.fromGps(22.75, 75.89),
      signedIn: true,
      appearance: looks,
    );
    lookTest('profile_me_new', page, wrap: wrap);
    group('with a photo', () {
      setUp(() => profiles.me = _complete);
      lookTest('profile_me', page, wrap: wrap);
    });
  });

  group('Profile builder', () {
    Future<ProfileBuilderBloc> pumpBuilder(
      WidgetTester tester, {
      AppStrings? strings,
    }) async {
      phoneSize(tester);
      await tester.pumpWidget(app(const ProfileBuilderPage(), strings));
      await tester.pumpAndSettle();
      return tester
          .element(find.byType(AnimatedSwitcher))
          .read<ProfileBuilderBloc>();
    }

    /// Taps a step in the header; its name shows once it is open.
    Future<void> openStep(WidgetTester tester, int step) async {
      final tab = find.byKey(Key('builder_step_$step'));
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: tab, matching: find.byType(Text)),
        findsOneWidget,
      );
    }

    testWidgets('speaks Hinglish when the user picked it', (tester) async {
      await pumpBuilder(tester, strings: AppStrings.hinglish);

      expect(tester.takeException(), isNull);
      expect(find.text('Apna vibe set kar'), findsOneWidget);
      expect(find.text('Step 1 / 5 · 0% done'), findsOneWidget);
      for (final name in AppStrings.hinglish.profile.steps) {
        expect(find.bySemanticsLabel(name), findsOneWidget);
      }
      expect(find.text('Pehle basics'), findsOneWidget);
      expect(find.text('Naam'), findsOneWidget);
      expect(find.text('Tera first name'), findsOneWidget);
      expect(find.text('Birthday select kar'), findsOneWidget);
      expect(find.text('Main hoon'), findsOneWidget);
      expect(find.text('Ladki'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Ladkiyan'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Aage chal'), findsOneWidget);
    });

    testWidgets('chips show words; the saved values stay the same', (
      tester,
    ) async {
      final bloc = await pumpBuilder(tester);
      final words = AppStrings.english.profile;

      await tester.tap(find.text(words.genderWoman));
      await tester.scrollUntilVisible(
        find.text(words.showEveryone),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(words.showEveryone));
      await tester.pump();
      expect(bloc.state.draft.gender, 'female');
      expect(bloc.state.draft.showMe, ['female', 'male', 'non_binary']);

      // Step 4: vibes are saved as they are written.
      await openStep(tester, 3);
      expect(
        find.text(words.vibesPicked(0, MyProfile.maxInterests)),
        findsOneWidget,
      );
      await tester.tap(find.text('Cafés'));
      await tester.pump();
      expect(bloc.state.draft.interests, ['Cafés']);
      expect(
        find.text(words.vibesPicked(1, MyProfile.maxInterests)),
        findsOneWidget,
      );

      // Step 5: an English prompt is saved in its fixed (Hinglish) wording.
      await openStep(tester, 4);
      expect(find.text(words.promptsTitle), findsOneWidget);
      await tester.tap(find.text(words.promptPerfectSunday));
      await tester.pumpAndSettle();
      expect(bloc.state.draft.prompts.single.question, 'Mera perfect Sunday…');
      expect(find.text(words.promptPerfectSunday), findsOneWidget);
      expect(find.text(words.answerHint), findsOneWidget);
      expect(find.byTooltip(words.removePrompt), findsOneWidget);
    });

    testWidgets('saving without the basics says what is missing', (
      tester,
    ) async {
      final bloc = await pumpBuilder(tester);
      final words = AppStrings.english.profile;

      await openStep(tester, 4);
      await tester.tap(find.byKey(const Key('builder_done')));
      await tester.pumpAndSettle();

      expect(find.text(words.basicsFirst), findsOneWidget);
      expect(bloc.state.step, 0);
      expect(find.text(words.basicsTitle), findsOneWidget);
      expect(profiles.saved, isEmpty);
    });

    group('with a profile', () {
      setUp(() => profiles.me = _finished);

      testWidgets('the fields start with what is saved', (tester) async {
        await pumpBuilder(tester);
        expect(find.text('Kavya'), findsOneWidget);
        await openStep(tester, 2);
        expect(find.text('Chai > coffee'), findsOneWidget);
      });

      testWidgets('a photo can be removed; the next one becomes the main', (
        tester,
      ) async {
        final bloc = await pumpBuilder(tester);
        final words = AppStrings.english.profile;
        await openStep(tester, 1);
        expect(find.byKey(const Key('builder_addPhoto')), findsOneWidget);
        expect(find.text(words.mainPhoto), findsOneWidget);
        await tester.tap(find.byTooltip(words.removePrompt).first);
        await tester.pump();
        expect(bloc.state.draft.photos, ['https://img.example.com/2.jpg']);
        expect(find.text(words.mainPhoto), findsOneWidget);
      });

      for (final (i, name) in const [
        'basics',
        'photos',
        'about',
        'vibes',
        'prompts',
      ].indexed) {
        lookTest(
          'profile_builder_$name',
          ProfileBuilderPage.new,
          act: (tester, _) async {
            tester
                .element(find.byType(AnimatedSwitcher))
                .read<ProfileBuilderBloc>()
                .add(BuilderStepTo(i));
            await settle(tester);
          },
        );
      }
    });
  });

  group('ProfileBuilderBloc', () {
    test('save without basics: a typed failure, back to step 1', () async {
      final bloc = ProfileBuilderBloc(
        getMyProfile: GetMyProfile(profiles),
        saveMyProfile: SaveMyProfile(profiles),
        uploadPhoto: UploadProfilePhoto(_Media()),
      )..add(const BuilderStepTo(4));
      await bloc.stream.firstWhere((s) => s.step == 4);

      bloc.add(const BuilderSaveRequested());
      final s = await bloc.stream.firstWhere((s) => s.tick == 1);

      expect(s.failure, isA<ProfileBasicsMissingFailure>());
      expect(s.step, 0);
      expect(profiles.saved, isEmpty);
      await bloc.close();
    });
  });

  group('labels', () {
    final en = AppStrings.english.profile;
    final hi = AppStrings.hinglish.profile;

    test('every prompt has words in both languages; Hinglish is the saved '
        'wording', () {
      for (final q in kPrompts) {
        expect(promptLabel(hi, q), q);
        expect(promptLabel(en, q), isNot(isEmpty));
      }
      expect(promptLabel(en, 'Mera perfect Sunday…'), 'My perfect Sunday…');
      expect(promptLabel(en, 'An old custom prompt…'), 'An old custom prompt…');
    });

    test('genders, "show me" and gaps are words, keyed by what is saved', () {
      expect(kGenders.map((g) => genderLabel(en, g)), [
        en.genderWoman,
        en.genderMan,
        en.genderNonBinary,
      ]);
      expect(genderLabel(hi, 'female'), 'Ladki');
      expect(kShowMe.keys.map((c) => showMeLabel(hi, c)), [
        'Ladkiyan',
        'Ladke',
        'Sab',
      ]);
      expect(const MyProfile().missing.map((k) => profileGapLabel(en, k)), [
        en.gapBasics,
        en.gapPhoto,
        en.gapBio,
        en.gapVibes(3),
      ]);
    });

    test('profileFailureMessage', () {
      final l10n = AppStrings.english;
      expect(
        profileFailureMessage(ProfileBasicsMissingFailure(), l10n),
        l10n.profile.basicsFirst,
      );
      expect(
        profileFailureMessage(
          ProfileBasicsMissingFailure(),
          AppStrings.hinglish,
        ),
        'Basics pehle bhar do — naam, birthday (18+) aur gender 🙏',
      );
      expect(
        profileFailureMessage(
          ServerFailure(errorCode: 'upload_failed', message: 'Upload failed'),
          l10n,
        ),
        l10n.profile.photoUploadFailed,
      );
      expect(
        profileFailureMessage(NetworkFailure(), l10n),
        l10n.common.noInternet,
      );
      expect(
        profileFailureMessage(
          ServerFailure(errorCode: 'BAD', message: 'Bio is too long'),
          l10n,
        ),
        'Bio is too long',
      );
    });
  });
}
