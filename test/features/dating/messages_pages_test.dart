import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/art/page_aura.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/features/auth/domain/usecases/request_otp.dart';
import 'package:rasa/features/auth/domain/usecases/restore_session.dart';
import 'package:rasa/features/auth/domain/usecases/sign_out.dart';
import 'package:rasa/features/auth/domain/usecases/verify_otp.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/dating/domain/entities/dating_entities.dart';
import 'package:rasa/features/dating/domain/repositories/dating_repository.dart';
import 'package:rasa/features/dating/presentation/pages/chat_page.dart';
import 'package:rasa/features/dating/presentation/pages/chats_page.dart';
import 'package:rasa/features/dating/presentation/pages/match_page.dart';
import 'package:rasa/features/dost/domain/repositories/dost_repository.dart';
import 'package:rasa/features/dost/presentation/bloc/dost_status_bloc.dart';
import 'package:rasa/features/dost/presentation/widgets/dost_home_card.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_dost.dart';
import '../../helpers/fake_safety.dart';
import '../../helpers/preview.dart';

class _Dating implements DatingRepository {
  List<DiscoverProfile> liked = const [];
  List<MatchSummary> matchList = const [];
  List<DatingConversation> convos = const [];
  List<DatingMessage> messageList = const [];
  Failure? failure;
  int listLoads = 0;
  int messageLoads = 0;
  int reads = 0;
  final sent = <String>[];

  Either<Failure, T> _answer<T>(T value) =>
      failure == null ? Right(value) : Left(failure!);

  @override
  Future<Either<Failure, List<MatchSummary>>> matches() async {
    listLoads++;
    return _answer(matchList);
  }

  @override
  Future<Either<Failure, List<DatingConversation>>> conversations() async =>
      _answer(convos);

  @override
  Future<Either<Failure, List<DiscoverProfile>>> likedMe() async =>
      _answer(liked);

  @override
  Future<Either<Failure, List<DatingMessage>>> messages(
    String conversationId,
    String myUserId,
  ) async {
    messageLoads++;
    return _answer(messageList);
  }

  @override
  Future<Either<Failure, DatingMessage>> sendMessage(
    String conversationId,
    String text,
  ) async {
    sent.add(text);
    final m = DatingMessage(id: 's${sent.length}', fromMe: true, text: text);
    messageList = [...messageList, m];
    return Right(m);
  }

  @override
  Future<Either<Failure, Unit>> markRead(String conversationId) async {
    reads++;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, MatchResult>> swipe({
    required String toUser,
    required String type,
  }) async => const Right(MatchResult(matched: false));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _people = ['Riya', 'Ananya', 'Meher', 'Kavya', 'Sana', 'Ira'];
const _lasts = [
  'Haha okay, Saturday it is. Same café?',
  'I finally watched that film you told me about',
  'See you there',
  'Poha or jalebi, choose wisely',
  'The concert was unreal',
  '',
];

DatingMessage _msg(int i, bool mine, String text) =>
    DatingMessage(id: 'm$i', fromMe: mine, text: text);

final _thread = [
  _msg(0, false, 'Hey! Your weekend photo is from Mandu, right?'),
  _msg(1, true, 'It is. Monsoon, two years ago.'),
  _msg(2, true, 'Still the best drive from Indore'),
  _msg(3, false, 'Agreed'),
  _msg(4, false, 'I went in July and got completely drenched'),
  _msg(5, false, 'Worth it though'),
  _msg(
    6,
    true,
    'Always. Do you know the small tea place just before the fort gate? '
    'They make it in clay cups.',
  ),
  _msg(7, false, 'Haha okay, Saturday it is. Same café?'),
];

void main() {
  late _Dating dating;
  final en = AppStrings.english.dating;

  setUp(() {
    dating = _Dating();
    sl
      ..registerSingleton<DatingRepository>(dating)
      ..registerSingleton<DostRepository>(FakeDostRepository())
      ..registerSingleton<ExternalActions>(FakeExternalActions());
    registerDatingFeature();
    registerDostFeature();
  });
  tearDown(sl.reset);

  void fill() {
    dating
      ..liked = const [
        DiscoverProfile(
          userId: 'z',
          name: 'Zoya',
          age: 26,
          superLike: true,
          verified: true,
          photos: ['z.jpg'],
          bio: 'Slow mornings, loud music, and the last piece of cake.',
        ),
        DiscoverProfile(userId: 'n', name: 'Naina', age: 25),
      ]
      ..matchList = [
        for (final (i, name) in _people.indexed)
          MatchSummary(
            id: 'm$i',
            conversationId: 'c$i',
            name: name,
            otherUserId: 'u$i',
            photo: i.isEven ? 'photo-$i.jpg' : null,
          ),
      ]
      ..convos = [
        for (final (i, text) in _lasts.indexed)
          DatingConversation(
            id: 'c$i',
            lastText: text,
            unread: i == 0
                ? 2
                : i == 1
                ? 1
                : 0,
          ),
      ];
  }

  Future<void> pumpPage(
    WidgetTester tester,
    Widget home, {
    ThemeData? theme,
    double textScale = 1,
    double width = 390,
    double height = 844,
    AppStrings? strings,
  }) async {
    usePhone(tester, width: width, height: height);
    await preparePreview(tester);
    final auth = FakeAuthRepository();
    final authBloc = AuthBloc(
      requestOtp: RequestOtp(auth),
      verifyOtp: VerifyOtp(auth),
      restoreSession: RestoreSession(auth),
      signOut: SignOut(auth),
    );
    addTearDown(authBloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: authBloc,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme ?? AppTheme.dark,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: AppStringsScope(
              strings: strings ?? AppStrings.english,
              child: child!,
            ),
          ),
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // As the shell shows it: on the aura.
  Widget tab({VoidCallback? onDiscover}) => Scaffold(
    body: Stack(
      children: [
        const PageAura(height: 300),
        DatingChatsPage(
          showBack: false,
          onDiscover: onDiscover,
          top: BlocProvider(
            create: (_) =>
                sl<DostStatusBloc>()..add(const DostStatusRequested()),
            child: const DostHomeCard(),
          ),
        ),
      ],
    ),
  );
  Widget chat() => const DatingChatPage(
    conversationId: 'c0',
    title: 'Riya',
    otherUserId: 'u0',
    photo: 'photo-0.jpg',
  );
  final input = find.descendant(
    of: find.byKey(const Key('chat_input')),
    matching: find.byType(TextField),
  );

  for (final (mode, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    group(mode, () {
      testWidgets('Messages at a normal size', (tester) async {
        fill();
        await pumpPage(tester, tab(), theme: theme);
        expect(tester.takeException(), isNull);
        await shoot(tester, 'dating_messages_$mode');
      });

      testWidgets('every page fits 360 px with large text', (tester) async {
        Future<void> page(String name, Widget home, {AppStrings? s}) async {
          await pumpPage(
            tester,
            KeyedSubtree(key: UniqueKey(), child: home),
            theme: theme,
            width: 360,
            height: 740,
            textScale: 1.3,
            strings: s,
          );
          expect(tester.takeException(), isNull, reason: name);
          await shoot(tester, 'dating_${name}_small_$mode');
        }

        await page('messages_empty', tab(onDiscover: () {}));
        await page('chat_empty', chat(), s: AppStrings.hinglish);
        fill();
        dating.messageList = _thread;
        await page('messages', tab(), s: AppStrings.hinglish);
        await page('chat', chat());
        await page(
          'match',
          const DatingMatchPage(
            profile: DiscoverProfile(
              userId: 'u',
              name: 'Isha',
              photos: ['isha.jpg'],
            ),
          ),
          s: AppStrings.hinglish,
        );
      });

      testWidgets('chat, liker sheet and match at a normal size', (
        tester,
      ) async {
        await pumpPage(tester, chat(), theme: theme);
        await shoot(tester, 'dating_chat_empty_$mode');
        fill();
        dating.messageList = _thread;
        await pumpPage(
          tester,
          KeyedSubtree(key: UniqueKey(), child: chat()),
          theme: theme,
        );
        await tester.enterText(
          input,
          'Same café. I will be the one who ordered two cold coffees and is '
          'pretending the second is for you.',
        );
        await tester.pump();
        await shoot(tester, 'dating_chat_$mode');
        await pumpPage(tester, const DatingChatsPage(), theme: theme);
        await tester.tap(find.byKey(const Key('likesYou_z')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await shoot(tester, 'dating_liker_$mode');
        await tester.tap(find.byKey(const Key('liker_pass')));
        await tester.pumpAndSettle();
        await pumpPage(
          tester,
          KeyedSubtree(
            key: UniqueKey(),
            child: const DatingMatchPage(
              profile: DiscoverProfile(userId: 'u', name: 'Isha'),
            ),
          ),
          theme: theme,
        );
        expect(tester.takeException(), isNull);
        await shoot(tester, 'dating_match_nophoto_$mode');
      });
    });
  }

  group('Messages', () {
    testWidgets('as a tab: Dost on top, no back button, room for the bar', (
      tester,
    ) async {
      fill();
      await pumpPage(tester, tab());

      expect(find.byType(PageHeader), findsNothing);
      expect(find.text(en.chatsTitle), findsOneWidget);
      final dost = tester.getTopLeft(find.byKey(const Key('home_dost'))).dy;
      expect(dost, greaterThan(tester.getTopLeft(find.text(en.chatsTitle)).dy));
      expect(dost, lessThan(tester.getTopLeft(find.text(en.likesYou(2))).dy));

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(
        844 - tester.getBottomLeft(find.byKey(const Key('chats_row_c4'))).dy,
        greaterThanOrEqualTo(AppSpace.tabBottom - 1),
      );
    });

    testWidgets('Dost shows with no matches too; the empty page offers '
        'Discover', (tester) async {
      var opened = false;
      await pumpPage(tester, tab(onDiscover: () => opened = true));

      expect(find.byKey(const Key('home_dost')), findsOneWidget);
      expect(find.text(en.noMatchesYet), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('chats_discover')));
      await tester.tap(find.byKey(const Key('chats_discover')));
      expect(opened, isTrue);
    });

    testWidgets('someone nobody wrote to is a new match, not a row', (
      tester,
    ) async {
      fill();
      await pumpPage(tester, const DatingChatsPage());

      expect(find.byKey(const Key('chats_match_m5')), findsOneWidget);
      expect(find.byKey(const Key('chats_row_c5')), findsNothing);
      expect(find.byKey(const Key('chats_match_m0')), findsNothing);
      expect(find.byKey(const Key('chats_row_c0')), findsOneWidget);
      expect(find.text('2'), findsOneWidget, reason: 'unread');
    });

    testWidgets('search finds people by name, matches included', (
      tester,
    ) async {
      fill();
      await pumpPage(tester, const DatingChatsPage());
      final box = find.descendant(
        of: find.byKey(const Key('chats_search')),
        matching: find.byType(TextField),
      );

      await tester.enterText(box, 'ir');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('chats_row_c5')), findsOneWidget);
      expect(find.byKey(const Key('chats_row_c0')), findsNothing);
      expect(find.text(en.newMatches), findsNothing);

      await tester.enterText(box, 'nobody');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(en.nobodyByThatName), findsOneWidget);

      await tester.enterText(box, '');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('chats_row_c0')), findsOneWidget);
    });

    testWidgets('a few chats need no search', (tester) async {
      fill();
      dating.convos = dating.convos.take(2).toList();
      await pumpPage(tester, const DatingChatsPage());
      expect(find.byKey(const Key('chats_search')), findsNothing);
    });

    testWidgets('pull to refresh keeps the list, and says when it failed', (
      tester,
    ) async {
      fill();
      await pumpPage(tester, const DatingChatsPage());
      expect(dating.listLoads, 1);

      dating.failure = NetworkFailure();
      await tester.fling(
        find.text('See you there'),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(dating.listLoads, 2);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(find.byKey(const Key('chats_row_c0')), findsOneWidget);
      expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);
    });

    testWidgets('back from a chat, what was read there is up to date', (
      tester,
    ) async {
      fill();
      await pumpPage(tester, const DatingChatsPage());
      await tester.tap(find.byKey(const Key('chats_row_c0')));
      await tester.pumpAndSettle();
      expect(find.byType(DatingChatPage), findsOneWidget);

      dating.convos = [
        for (final c in dating.convos)
          DatingConversation(id: c.id, lastText: c.lastText),
      ];
      await tester.tap(find.byTooltip(AppStrings.english.common.back));
      await tester.pumpAndSettle();
      expect(find.text('2'), findsNothing);
    });

    testWidgets('a hidden tab allows screenshots; coming back reloads', (
      tester,
    ) async {
      fill();
      await pumpPage(tester, const DatingChatsPage(active: false));
      expect(
        tester.widget<SecureScreen>(find.byType(SecureScreen)).active,
        isFalse,
      );
      expect(dating.listLoads, 1);

      await pumpPage(tester, const DatingChatsPage());
      expect(
        tester.widget<SecureScreen>(find.byType(SecureScreen)).active,
        isTrue,
      );
      expect(dating.listLoads, 2);
    });
  });

  group('Chat', () {
    testWidgets('a starter fills the box and sends nothing', (tester) async {
      await pumpPage(tester, chat());
      expect(find.text(en.firstMeetTip), findsOneWidget);
      expect(en.starters.length, inInclusiveRange(3, 4));

      await tester.tap(find.byKey(const Key('chat_starter_1')));
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(input).controller!.text, en.starters[1]);
      expect(dating.sent, isEmpty);

      await tester.tap(find.byKey(const Key('chat_send')));
      await tester.pumpAndSettle();
      expect(dating.sent, [en.starters[1]]);
      expect(find.text(en.startersTitle), findsNothing);
      expect(find.text(en.starters[1]), findsOneWidget);
    });

    testWidgets('the box grows to five lines and no further', (tester) async {
      await pumpPage(tester, chat());
      double height() => tester.getSize(input).height;

      final one = height();
      await tester.enterText(input, List.filled(5, 'x').join('\n'));
      await tester.pump();
      final five = height();
      await tester.enterText(input, List.filled(9, 'x').join('\n'));
      await tester.pump();

      expect(five, greaterThan(one));
      expect(height(), five);
    });

    testWidgets('a long chat opens at the newest message and stays there', (
      tester,
    ) async {
      dating.messageList = [
        for (var i = 0; i < 40; i++) _msg(i, i.isOdd, 'line $i'),
      ];
      await pumpPage(tester, chat());
      expect(find.text('line 39').hitTestable(), findsOneWidget);
      expect(find.text('line 0'), findsNothing);

      dating.messageList = [...dating.messageList, _msg(40, false, 'one more')];
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('one more').hitTestable(), findsOneWidget);

      // Sending from further up comes back down.
      await tester.drag(
        find.byKey(const Key('chat_list')),
        const Offset(0, 900),
      );
      await tester.pumpAndSettle();
      expect(find.text('one more'), findsNothing);
      await tester.enterText(input, 'mine');
      await tester.tap(find.byKey(const Key('chat_send')));
      await tester.pumpAndSettle();
      expect(find.text('mine').hitTestable(), findsOneWidget);
    });

    testWidgets('looks for new messages every 5 seconds while open', (
      tester,
    ) async {
      await pumpPage(tester, chat());
      final start = dating.messageLoads;
      expect(start, 1);
      expect(dating.reads, 1);

      await tester.pump(const Duration(seconds: 5));
      expect(dating.messageLoads, 2);
      expect(dating.reads, 1, reason: 'nothing new');

      dating.messageList = [_msg(0, false, 'Hey you')];
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(find.text('Hey you'), findsOneWidget);
      expect(dating.reads, 2);

      // Closing the chat ends it.
      await tester.pumpWidget(const SizedBox());
      final loads = dating.messageLoads;
      await tester.pump(const Duration(seconds: 30));
      expect(dating.messageLoads, loads);
    });

    testWidgets('stops in the background; looks at once when back', (
      tester,
    ) async {
      await pumpPage(tester, chat());
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pump(const Duration(seconds: 60));
      expect(dating.messageLoads, 1);

      for (final s in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pump();
      expect(dating.messageLoads, 2);
      await tester.pump(const Duration(seconds: 5));
      expect(dating.messageLoads, 3);
    });

    testWidgets('could not load: says why, and retry opens it', (tester) async {
      dating.failure = NetworkFailure();
      await pumpPage(tester, chat());
      expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);

      dating
        ..failure = null
        ..messageList = [_msg(0, false, 'Hey you')];
      await tester.tap(find.byKey(const Key('reload_button')));
      await tester.pumpAndSettle();
      expect(find.text('Hey you'), findsOneWidget);
    });
  });

  testWidgets('Match: one medium haptic, then "Say hello" opens the chat', (
    tester,
  ) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpPage(
      tester,
      const DatingMatchPage(
        profile: DiscoverProfile(userId: 'u1', name: 'Isha'),
        conversationId: 'c9',
      ),
    );
    expect(haptics, ['HapticFeedbackType.mediumImpact']);

    await tester.tap(find.byKey(const Key('match_sayHello')));
    await tester.pumpAndSettle();
    expect(find.byType(DatingChatPage), findsOneWidget);
    expect(find.byType(DatingMatchPage), findsNothing);
  });
}
