import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/art/page_aura.dart';
import 'package:rasa/features/dating/domain/entities/dating_entities.dart';
import 'package:rasa/features/dating/domain/repositories/dating_repository.dart';
import 'package:rasa/features/dating/domain/usecases/dating_usecases.dart';
import 'package:rasa/features/dating/presentation/bloc/discover_bloc.dart';
import 'package:rasa/features/dating/presentation/pages/discover_page.dart';
import 'package:rasa/features/dating/presentation/pages/discover_profile_page.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/profile/domain/entities/my_profile.dart';
import 'package:rasa/features/profile/domain/repositories/my_profile_repository.dart';
import 'package:rasa/features/profile/domain/usecases/my_profile_usecases.dart';

import '../../helpers/fake_stays.dart';
import '../../helpers/preview.dart';

const _people = [
  DiscoverProfile(
    userId: 'a',
    name: 'Isha',
    age: 24,
    job: 'Architect',
    bio: 'Filter coffee, long drives and bad puns.',
    verified: true,
    photos: ['one.jpg', 'two.jpg', 'three.jpg'],
    interests: ['Chai', 'Books', 'Treks', 'Films'],
    prompts: [
      ProfilePrompt(
        question: 'Mera perfect Sunday…',
        answer: 'Poha, then hills',
      ),
    ],
  ),
  DiscoverProfile(
    userId: 'b',
    name: 'Riya',
    age: 26,
    interests: ['Jazz', 'Pottery'],
    prompts: [
      ProfilePrompt(
        question: 'Mera perfect Sunday…',
        answer: 'A long lunch that turns into dinner',
      ),
    ],
  ),
];

class _Dating implements DatingRepository {
  final List<String> swipes = [];
  Failure? swipeFailure;
  List<DiscoverProfile> deck = _people;

  @override
  Future<Either<Failure, List<DiscoverProfile>>> feed({String? city}) async =>
      Right(deck);

  @override
  Future<Either<Failure, MatchResult>> swipe({
    required String toUser,
    required String type,
  }) async {
    swipes.add('$type:$toUser');
    return swipeFailure == null
        ? const Right(MatchResult(matched: false))
        : Left(swipeFailure!);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Me implements MyProfileRepository {
  _Me(this.me);
  final MyProfile me;
  @override
  Future<Either<Failure, MyProfile?>> mine() async => Right(me);
  @override
  Future<Either<Failure, MyProfile>> save(MyProfile profile) async =>
      Right(profile);
}

final _complete = MyProfile(
  name: 'Kavya',
  dob: DateTime(DateTime.now().year - 24),
  gender: 'female',
  photos: const ['p.jpg'],
  bio: 'Hi',
  interests: const ['Cafés', 'Music', 'Books'],
);

void main() {
  late _Dating dating;
  setUp(() => dating = _Dating());

  const bar = 100.0;
  final card = find.byKey(const Key('discover_topCard'));

  Future<void> pump(
    WidgetTester tester, {
    ThemeData? theme,
    MyProfile? me,
    double width = 390,
    double height = 800,
    double textScale = 1,
  }) async {
    usePhone(tester, width: width, height: height);
    await preparePreview(tester);
    final discover = DiscoverBloc(
      getFeed: GetDatingFeed(dating),
      swipe: SwipeProfile(dating),
      getMyProfile: GetMyProfile(_Me(me ?? _complete)),
      rewind: RewindSwipe(dating),
    )..add(const DiscoverRequested());
    final places = FakeLocationRepository();
    final location = LocationBloc(
      getSaved: GetSavedLocation(places),
      detect: DetectLocation(places),
      save: SaveLocation(places),
    );
    addTearDown(discover.close);
    addTearDown(location.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: discover),
          BlocProvider.value(value: location),
        ],
        child: MaterialApp(
          theme: theme ?? AppTheme.dark,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          // As the shell shows it: on the aura, above the navigation bar.
          home: Scaffold(
            body: Stack(
              children: [
                const PageAura(height: 300),
                Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(padding: const EdgeInsets.only(bottom: bar)),
                    child: DiscoverPage(onCompleteProfile: () {}),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('drag right likes, drag left passes, up is a super like', (
    tester,
  ) async {
    await pump(tester);
    await tester.drag(card, const Offset(220, 10));
    await tester.pumpAndSettle();
    expect(dating.swipes, ['like:a']);
    await tester.drag(card, const Offset(-220, 10));
    await tester.pumpAndSettle();
    expect(dating.swipes, ['like:a', 'pass:b']);
    expect(find.text(AppStrings.english.dating.deckEmptyTitle), findsOneWidget);
  });

  testWidgets('up is a super like', (tester) async {
    await pump(tester);
    await tester.drag(card, const Offset(5, -260));
    await tester.pumpAndSettle();
    expect(dating.swipes, ['super_like:a']);
  });

  testWidgets('leaving Discover before any swipe is fine', (tester) async {
    await pump(tester);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('a small drag comes back and decides nothing', (tester) async {
    await pump(tester);
    final home = tester.getCenter(find.text('Isha, 24'));
    await tester.drag(card, const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(dating.swipes, isEmpty);
    expect(
      (tester.getCenter(find.text('Isha, 24')) - home).distance,
      lessThan(1),
    );
  });

  testWidgets('the buttons do the same, once even when tapped twice', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('discover_like')));
    await tester.tap(find.byKey(const Key('discover_like')));
    await tester.pumpAndSettle();
    expect(dating.swipes, ['like:a']);
    await tester.tap(find.byKey(const Key('discover_pass')));
    await tester.pumpAndSettle();
    expect(dating.swipes.last, 'pass:b');
  });

  testWidgets('out of likes: the same card is back and works again', (
    tester,
  ) async {
    await pump(tester);
    dating.swipeFailure = ServerFailure(
      errorCode: 'LIKE_LIMIT',
      message: 'No likes left today',
    );
    await tester.tap(find.byKey(const Key('discover_like')));
    await tester.pumpAndSettle();
    expect(find.text('No likes left today'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Isha, 24').hitTestable(), findsOneWidget);
    await tester.tap(find.byKey(const Key('discover_pass')));
    await tester.pumpAndSettle();
    expect(dating.swipes.last, 'pass:a');
  });

  testWidgets('the name opens the whole profile; liking there counts', (
    tester,
  ) async {
    await pump(tester, height: 900);
    await tester.tap(find.byKey(const Key('discover_openProfile')));
    await tester.pumpAndSettle();
    expect(find.byType(DiscoverProfilePage), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Poha, then hills'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('discoverProfile_like')));
    await tester.pumpAndSettle();
    expect(dating.swipes, ['like:a']);
  });

  testWidgets('the buttons stay above the navigation bar', (tester) async {
    await pump(tester, width: 360, height: 640, textScale: 1.3);
    for (final name in ['rewind', 'pass', 'like', 'superLike']) {
      final box = tester.getRect(find.byKey(Key('discover_$name')));
      expect(box.bottom, lessThanOrEqualTo(640 - bar), reason: name);
      expect(box.left, greaterThanOrEqualTo(0), reason: name);
      expect(box.right, lessThanOrEqualTo(360), reason: name);
    }
  });

  testWidgets('a like sends up hearts, once', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('discover_like')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.hasRunningAnimations, isTrue);
    await shoot(tester, 'discover_burst');
    // Ends by itself.
    await tester.pumpAndSettle();
    expect(dating.swipes, ['like:a']);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('Discover fits a small phone with large text: $name', (
      tester,
    ) async {
      await pump(tester, theme: theme, width: 360, height: 640, textScale: 1.3);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('discover_like')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'the card without photos');
    });

    testWidgets('pictures of Discover: $name', (tester) async {
      await pump(tester, theme: theme);
      await shoot(tester, 'discover_card_$name');
      final drag = await tester.startGesture(tester.getCenter(card));
      for (var i = 0; i < 12; i++) {
        await drag.moveBy(const Offset(11, 1));
      }
      await tester.pump();
      await shoot(tester, 'discover_drag_$name');
      await drag.up();
      await tester.pumpAndSettle();
      await shoot(tester, 'discover_words_$name');
    });
  }

  testWidgets('pictures of the profile and the gate', (tester) async {
    await pump(tester, theme: AppTheme.light, height: 1500);
    await tester.tap(find.byKey(const Key('discover_openProfile')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await shoot(tester, 'discover_profile');
  });

  for (final (name, theme, width, scale) in [
    ('light', AppTheme.light, 360.0, 1.3),
    ('dark', AppTheme.dark, 390.0, 1.0),
  ]) {
    testWidgets('the profile, the gate and an empty deck: $name', (
      tester,
    ) async {
      await pump(tester, theme: theme, width: width, textScale: scale);
      await tester.tap(find.byKey(const Key('discover_openProfile')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await shoot(tester, 'discover_profile_$name');
      await tester.pumpWidget(const SizedBox());

      await pump(
        tester,
        theme: theme,
        width: width,
        textScale: scale,
        me: _complete.copyWith(photos: const [], bio: ''),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await shoot(tester, 'discover_gate_$name');
      await tester.pumpWidget(const SizedBox());

      dating.deck = const [];
      await pump(tester, theme: theme, width: width, textScale: scale);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await shoot(tester, 'discover_empty_$name');
    });
  }
}
