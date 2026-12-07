import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/auth/domain/usecases/request_otp.dart';
import 'package:rasa/features/auth/domain/usecases/restore_session.dart';
import 'package:rasa/features/auth/domain/usecases/sign_out.dart';
import 'package:rasa/features/auth/domain/usecases/verify_otp.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/dating/domain/entities/dating_entities.dart';
import 'package:rasa/features/dating/domain/repositories/dating_repository.dart';
import 'package:rasa/features/dating/domain/usecases/dating_usecases.dart';
import 'package:rasa/features/dating/presentation/bloc/discover_bloc.dart';
import 'package:rasa/features/dating/presentation/pages/chat_page.dart';
import 'package:rasa/features/dating/presentation/pages/chats_page.dart';
import 'package:rasa/features/dating/presentation/pages/discover_page.dart';
import 'package:rasa/features/dating/presentation/pages/match_page.dart';
import 'package:rasa/features/dating/presentation/utils/dating_failure_message.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/domain/repositories/location_repository.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/profile/domain/entities/my_profile.dart';
import 'package:rasa/features/profile/domain/repositories/my_profile_repository.dart';
import 'package:rasa/features/profile/domain/usecases/my_profile_usecases.dart';

import '../../helpers/fake_auth_repository.dart';

class _Profiles implements MyProfileRepository {
  _Profiles(this.me);
  final MyProfile? me;

  @override
  Future<Either<Failure, MyProfile?>> mine() async => Right(me);

  @override
  Future<Either<Failure, MyProfile>> save(MyProfile profile) async =>
      Right(profile);
}

class _Dating implements DatingRepository {
  List<DiscoverProfile> deck = const [
    DiscoverProfile(
      userId: 'u1',
      name: 'Isha',
      age: 24,
      verified: true,
      interests: ['Chai', 'Books'],
      prompts: [
        ProfilePrompt(
          question: 'Mera perfect Sunday…',
          answer: 'Poha aur long drive',
        ),
      ],
    ),
  ];
  Failure? feedFailure;
  Either<Failure, DiscoverProfile?> rewindAnswer = Left(
    ServerFailure(
      errorCode: 'PLUS_REQUIRED',
      message: 'Rewind is a Plus thing',
    ),
  );
  List<DiscoverProfile> liked = const [];
  List<MatchSummary> matchList = const [];
  List<DatingConversation> convos = const [];
  Failure? listFailure;
  List<DatingMessage> messageList = const [];
  Failure? sendFailure;

  @override
  Future<Either<Failure, List<DiscoverProfile>>> feed({String? city}) async =>
      feedFailure == null ? Right(deck) : Left(feedFailure!);

  @override
  Future<Either<Failure, MatchResult>> swipe({
    required String toUser,
    required String type,
  }) async => const Right(MatchResult(matched: false));

  @override
  Future<Either<Failure, List<MatchSummary>>> matches() async =>
      listFailure == null ? Right(matchList) : Left(listFailure!);

  @override
  Future<Either<Failure, List<DatingConversation>>> conversations() async =>
      listFailure == null ? Right(convos) : Left(listFailure!);

  @override
  Future<Either<Failure, List<DatingMessage>>> messages(
    String conversationId,
    String myUserId,
  ) async => Right(messageList);

  @override
  Future<Either<Failure, DatingMessage>> sendMessage(
    String conversationId,
    String text,
  ) async => sendFailure == null
      ? Right(DatingMessage(id: 'sent', fromMe: true, text: text))
      : Left(sendFailure!);

  @override
  Future<Either<Failure, Unit>> markRead(String conversationId) async =>
      const Right(unit);

  @override
  Future<Either<Failure, List<DiscoverProfile>>> likedMe() async =>
      Right(liked);

  @override
  Future<Either<Failure, DiscoverProfile?>> rewind() async => rewindAnswer;

  @override
  Future<Either<Failure, SwipeLimits>> limits() async =>
      const Right(SwipeLimits(plus: false, likesLeft: 25, superLikesLeft: 1));
}

class _Locations implements LocationRepository {
  @override
  Future<UserLocation?> saved() async => null;

  @override
  Future<Either<Failure, UserLocation>> detect() async =>
      Right(UserLocation.fromGps(22.75, 75.89));

  @override
  Future<Either<Failure, UserLocation>> save(UserLocation location) async =>
      Right(location);
}

final _adult = DateTime(DateTime.now().year - 24, 1, 1);

/// Name, birthday, gender and vibes, but no photo or bio: 40%.
final _halfDone = MyProfile(
  name: 'Kavya',
  dob: _adult,
  gender: 'female',
  interests: const ['Cafés', 'Music', 'Books'],
);

final _complete = _halfDone.copyWith(photos: const ['p.jpg'], bio: 'Hi');

void main() {
  late _Dating dating;

  setUp(() {
    dating = _Dating();
    sl.registerSingleton<DatingRepository>(dating);
    registerDatingFeature();
  });
  tearDown(sl.reset);

  /// [home] the way the app shows it: blocs above, the words in the
  /// MaterialApp builder (English unless [strings] is given). Blocs are made
  /// inside the test so their work runs on the test's clock.
  Future<void> pumpPage(
    WidgetTester tester,
    Widget home, {
    AppStrings? strings,
    MyProfile? me,
  }) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final discover = DiscoverBloc(
      getFeed: GetDatingFeed(dating),
      swipe: SwipeProfile(dating),
      getMyProfile: GetMyProfile(_Profiles(me)),
      rewind: RewindSwipe(dating),
    )..add(const DiscoverRequested(city: 'Indore'));
    final locations = _Locations();
    final location = LocationBloc(
      getSaved: GetSavedLocation(locations),
      detect: DetectLocation(locations),
      save: SaveLocation(locations),
    );
    final auth = FakeAuthRepository();
    final authBloc = AuthBloc(
      requestOtp: RequestOtp(auth),
      verifyOtp: VerifyOtp(auth),
      restoreSession: RestoreSession(auth),
      signOut: SignOut(auth),
    );
    addTearDown(discover.close);
    addTearDown(location.close);
    addTearDown(authBloc.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: discover),
          BlocProvider.value(value: location),
          BlocProvider.value(value: authBloc),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          builder: (context, child) => AppStringsScope(
            strings: strings ?? AppStrings.english,
            child: child!,
          ),
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget discoverPage({VoidCallback? onComplete}) =>
      Scaffold(body: DiscoverPage(onCompleteProfile: onComplete ?? () {}));

  group('Discover', () {
    testWidgets('the profile gate speaks Hinglish', (tester) async {
      var opened = false;
      await pumpPage(
        tester,
        discoverPage(onComplete: () => opened = true),
        strings: AppStrings.hinglish,
        me: _halfDone,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Discover 💘'), findsOneWidget);
      expect(find.text('Is city ke log pehle dikhenge'), findsOneWidget);
      expect(find.text('Pehle apna profile complete kar'), findsOneWidget);
      expect(find.text('Tera profile'), findsOneWidget);
      expect(find.text('40% done'), findsOneWidget);
      expect(find.text('BAS YE BAAKI HAI'), findsOneWidget);
      expect(find.text('📸 Kam se kam 1 pic'), findsOneWidget);
      expect(find.text('✍️ Chhota sa bio'), findsOneWidget);
      expect(find.text('2 min lagenge, promise 🤞'), findsOneWidget);

      await tester.tap(find.byKey(const Key('discover_completeProfile')));
      expect(opened, isTrue);
    });

    testWidgets('the profile gate in English', (tester) async {
      await pumpPage(tester, discoverPage(), me: _halfDone);
      final words = AppStrings.english;

      expect(find.text(words.dating.gateTitle), findsOneWidget);
      expect(find.text(words.profile.yourProfile), findsOneWidget);
      expect(find.text(words.profile.percentDone(40)), findsOneWidget);
      expect(find.text(words.profile.gapPhoto), findsOneWidget);
      expect(find.text(words.profile.gapBio), findsOneWidget);
      expect(find.text(words.dating.gateAction), findsOneWidget);
    });

    testWidgets('a card: the prompt in the app language, the answer and '
        'vibes as written', (tester) async {
      await pumpPage(tester, discoverPage(), me: _complete);
      final words = AppStrings.english.dating;

      expect(find.text('Isha, 24'), findsOneWidget);
      expect(find.text(words.photosAfterMatch('Isha')), findsOneWidget);
      expect(find.text('MY PERFECT SUNDAY…'), findsOneWidget);
      expect(find.text('Poha aur long drive'), findsOneWidget);
      expect(find.text('Chai'), findsOneWidget);
      expect(find.text('Books'), findsOneWidget);
      expect(find.byTooltip(words.reportOrBlock), findsOneWidget);
      expect(find.byTooltip(words.selfieVerified), findsOneWidget);
    });

    testWidgets('a card in Hinglish keeps the saved prompt wording', (
      tester,
    ) async {
      await pumpPage(
        tester,
        discoverPage(),
        strings: AppStrings.hinglish,
        me: _complete,
      );

      expect(find.text('MERA PERFECT SUNDAY…'), findsOneWidget);
      expect(find.text('Isha ki photos match ke baad'), findsOneWidget);
      expect(find.byTooltip('Report ya block karo'), findsOneWidget);
    });

    testWidgets('rewind without Plus: the server says why, Plus is offered', (
      tester,
    ) async {
      await pumpPage(tester, discoverPage(), me: _complete);

      await tester.tap(find.byKey(const Key('discover_rewind')));
      await tester.pumpAndSettle();

      expect(find.text('Rewind is a Plus thing'), findsOneWidget);
      expect(find.text(AppStrings.english.dating.seePlus), findsOneWidget);
    });

    testWidgets('rewind offline: a snackbar in the app language', (
      tester,
    ) async {
      dating.rewindAnswer = Left(NetworkFailure());
      await pumpPage(
        tester,
        discoverPage(),
        strings: AppStrings.hinglish,
        me: _complete,
      );

      await tester.tap(find.byKey(const Key('discover_rewind')));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.hinglish.common.noInternet), findsOneWidget);
    });

    testWidgets('the deck failed to load: error, reason and refresh', (
      tester,
    ) async {
      dating.feedFailure = NetworkFailure();
      await pumpPage(tester, discoverPage(), me: _complete);
      final words = AppStrings.english;

      expect(find.text(words.dating.deckErrorTitle), findsOneWidget);
      expect(find.text(words.common.noInternet), findsOneWidget);
      expect(find.text(words.dating.refresh), findsOneWidget);
    });

    testWidgets('everyone seen: the empty deck', (tester) async {
      dating.deck = const [];
      await pumpPage(tester, discoverPage(), me: _complete);

      expect(
        find.text(AppStrings.english.dating.deckEmptyTitle),
        findsOneWidget,
      );
      expect(
        find.text(AppStrings.english.dating.deckEmptyHint),
        findsOneWidget,
      );
    });
  });

  group('Chats', () {
    void fillChats() {
      dating
        ..liked = const [
          DiscoverProfile(userId: 'z', name: 'Zoya', superLike: true),
        ]
        ..matchList = const [
          MatchSummary(
            id: 'm1',
            conversationId: 'c1',
            name: 'Riya',
            otherUserId: 'u2',
          ),
        ]
        ..convos = const [
          DatingConversation(id: 'c1', lastText: '', unread: 2),
        ];
    }

    testWidgets('likes, matches and chats speak Hinglish', (tester) async {
      fillChats();
      await pumpPage(
        tester,
        const DatingChatsPage(),
        strings: AppStrings.hinglish,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Chats'), findsOneWidget);
      expect(find.text('TUJHE LIKE KIYA 💌  1'), findsOneWidget);
      expect(find.text('NAYE MATCHES'), findsOneWidget);
      expect(find.text('Hi bolo 👋'), findsOneWidget);
      expect(find.text('Naya'), findsOneWidget);

      await tester.tap(find.byKey(const Key('likesYou_z')));
      await tester.pumpAndSettle();

      expect(
        find.text('Zoya ki photos sirf match ke baad dikhti hain.'),
        findsOneWidget,
      );
      expect(find.text('Pass'), findsOneWidget);
      expect(find.text('Wapas like karo 💘'), findsOneWidget);
    });

    testWidgets('the same list in English', (tester) async {
      fillChats();
      await pumpPage(tester, const DatingChatsPage());
      final words = AppStrings.english.dating;

      expect(find.text(words.likesYou(1)), findsOneWidget);
      expect(find.text(words.newMatches), findsOneWidget);
      expect(find.text(words.sayHi), findsOneWidget);
      expect(find.text(words.newBadge), findsOneWidget);
    });

    testWidgets('nothing yet: the empty line', (tester) async {
      await pumpPage(tester, const DatingChatsPage());

      expect(find.text(AppStrings.english.dating.noMatchesYet), findsOneWidget);
    });

    testWidgets('offline: says so instead of the list', (tester) async {
      dating.listFailure = NetworkFailure();
      await pumpPage(tester, const DatingChatsPage());

      expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);
    });
  });

  group('Chat', () {
    Widget chat() => const DatingChatPage(
      conversationId: 'c1',
      title: 'Riya',
      otherUserId: 'u2',
    );

    testWidgets('the safety tip and the box speak Hinglish', (tester) async {
      dating.messageList = const [
        DatingMessage(id: '1', fromMe: false, text: 'Hey!'),
      ];
      await pumpPage(tester, chat(), strings: AppStrings.hinglish);

      expect(tester.takeException(), isNull);
      expect(
        find.text('Aaj match hua · Pehli baar public place pe milo'),
        findsOneWidget,
      );
      expect(find.text('Message likho'), findsOneWidget);
      expect(find.text('Hey!'), findsOneWidget);
      expect(find.byTooltip('Report ya block karo'), findsOneWidget);
    });

    testWidgets('a message that did not send says why, in English', (
      tester,
    ) async {
      dating.sendFailure = NetworkFailure();
      await pumpPage(tester, chat());
      expect(find.text(AppStrings.english.dating.firstMeetTip), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Hi Riya');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);
      expect(find.text('Hi Riya'), findsNothing);
    });
  });

  group('Match', () {
    const isha = DiscoverProfile(userId: 'u1', name: 'Isha');

    testWidgets("it's a match, in Hinglish", (tester) async {
      await pumpPage(
        tester,
        const DatingMatchPage(profile: isha, conversationId: 'c9'),
        strings: AppStrings.hinglish,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Jodi ban gayi! 💛'), findsOneWidget);
      expect(
        find.text('Isha ko bhi aap pasand ho. Pehla message aap bhejo!'),
        findsOneWidget,
      );
      expect(find.text('Message bhejo'), findsOneWidget);
      expect(find.text('Aur dekho'), findsOneWidget);
    });

    testWidgets("it's a match, in English", (tester) async {
      await pumpPage(
        tester,
        const DatingMatchPage(profile: isha, conversationId: 'c9'),
      );
      final words = AppStrings.english.dating;

      expect(find.text(words.matchTitle), findsOneWidget);
      expect(find.text(words.matchBody('Isha')), findsOneWidget);
      expect(find.text(words.sendMessage), findsOneWidget);
    });
  });

  group('datingFailureMessage', () {
    test('a server message shows as it is; ours are translated', () {
      final hi = AppStrings.hinglish;
      final limit = ServerFailure(
        errorCode: 'LIKE_LIMIT',
        message: 'Aaj ke 25 likes ho gaye',
      );
      expect(datingFailureMessage(limit, hi), 'Aaj ke 25 likes ho gaye');
      expect(datingFailureMessage(NetworkFailure(), hi), hi.common.noInternet);
      expect(
        datingFailureMessage(
          ServerFailure(errorCode: 'INVALID_RESPONSE', code: 0),
          hi,
        ),
        hi.common.somethingBroke,
      );
    });
  });
}
