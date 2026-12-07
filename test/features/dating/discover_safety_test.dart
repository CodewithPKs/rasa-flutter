import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/dating/domain/entities/dating_entities.dart';
import 'package:rasa/features/dating/domain/repositories/dating_repository.dart';
import 'package:rasa/features/dating/domain/usecases/dating_usecases.dart';
import 'package:rasa/features/dating/presentation/bloc/chats_bloc.dart';
import 'package:rasa/features/dating/presentation/bloc/discover_bloc.dart';
import 'package:rasa/features/profile/domain/entities/my_profile.dart';
import 'package:rasa/features/profile/domain/repositories/my_profile_repository.dart';
import 'package:rasa/features/profile/domain/usecases/my_profile_usecases.dart';

final _me = MyProfile(
  name: 'Kavya',
  dob: DateTime(DateTime.now().year - 24, 1, 1),
  gender: 'female',
  photos: const ['p.jpg'],
  bio: 'Hi',
  interests: const ['Cafés', 'Music', 'Books'],
);

class _Profiles implements MyProfileRepository {
  @override
  Future<Either<Failure, MyProfile?>> mine() async => Right(_me);
  @override
  Future<Either<Failure, MyProfile>> save(MyProfile p) async => Right(p);
}

class _Dating implements DatingRepository {
  Failure? swipeFailure;
  DiscoverProfile? rewound;
  final List<String> swipes = [];

  @override
  Future<Either<Failure, List<DiscoverProfile>>> feed({String? city}) async =>
      const Right([
        DiscoverProfile(userId: 'a', name: 'Isha', verified: true),
        DiscoverProfile(userId: 'b', name: 'Riya'),
        DiscoverProfile(userId: 'c', name: 'Tara'),
      ]);

  @override
  Future<Either<Failure, MatchResult>> swipe({
    required String toUser,
    required String type,
  }) async {
    swipes.add('$type:$toUser');
    if (swipeFailure != null && type != 'pass') return Left(swipeFailure!);
    return Right(
      MatchResult(matched: type == 'like', conversationId: 'conv-$toUser'),
    );
  }

  @override
  Future<Either<Failure, DiscoverProfile?>> rewind() async => rewound == null
      ? Left(
          ServerFailure(errorCode: 'PLUS_REQUIRED', message: 'Rewind is Plus'),
        )
      : Right(rewound);

  @override
  Future<Either<Failure, List<DiscoverProfile>>> likedMe() async => const Right(
    [DiscoverProfile(userId: 'z', name: 'Zoya', superLike: true)],
  );

  @override
  Future<Either<Failure, List<MatchSummary>>> matches() async =>
      const Right([]);

  @override
  Future<Either<Failure, List<DatingConversation>>> conversations() async =>
      const Right([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Dating dating;

  DiscoverBloc build() {
    dating = _Dating();
    return DiscoverBloc(
      getFeed: GetDatingFeed(dating),
      swipe: SwipeProfile(dating),
      getMyProfile: GetMyProfile(_Profiles()),
      rewind: RewindSwipe(dating),
    );
  }

  Future<DiscoverBloc> ready() async {
    final bloc = build()..add(const DiscoverRequested());
    await bloc.stream.firstWhere((s) => s.status == DiscoverStatus.ready);
    return bloc;
  }

  test('verified badge comes through on the card', () async {
    final bloc = await ready();
    expect(bloc.state.current!.verified, isTrue);
    await bloc.close();
  });

  test('out of likes: the card comes back and Plus is offered', () async {
    final bloc = await ready();
    dating.swipeFailure = ServerFailure(
      errorCode: 'LIKE_LIMIT',
      message: 'Aaj ke 25 likes ho gaye',
    );
    bloc.add(const DiscoverSwiped('like'));
    final s = await bloc.stream.firstWhere((s) => s.noticeTick == 1);
    expect(s.index, 0); // Isha is back on top
    expect(s.noticeUpsell, isTrue);
    // The bloc keeps the failure; the page shows the server's own words.
    expect(s.notice, isA<ServerFailure>());
    expect(s.notice?.message, 'Aaj ke 25 likes ho gaye');
    await bloc.close();
  });

  test('rewind without Plus explains, with Plus puts them back', () async {
    final bloc = await ready();
    bloc.add(const DiscoverRewindPressed());
    var s = await bloc.stream.firstWhere((s) => s.noticeTick == 1);
    expect(s.noticeUpsell, isTrue);

    dating.rewound = const DiscoverProfile(userId: 'q', name: 'Quinn');
    bloc.add(const DiscoverRewindPressed());
    s = await bloc.stream.firstWhere((s) => s.profiles.length == 4);
    expect(s.current!.name, 'Quinn');
    await bloc.close();
  });

  test('a blocked person leaves the deck', () async {
    final bloc = await ready();
    bloc.add(const DiscoverProfileRemoved('a'));
    final s = await bloc.stream.firstWhere((s) => s.profiles.length == 2);
    expect(s.current!.name, 'Riya');
    await bloc.close();
  });

  test('likes you: liking back opens the new chat', () async {
    final d = _Dating();
    final bloc = ChatsBloc(
      getMatches: GetDatingMatches(d),
      getConversations: GetDatingConversations(d),
      getLikedMe: GetLikedMe(d),
      swipe: SwipeProfile(d),
    )..add(const ChatsRequested());
    final ready = await bloc.stream.firstWhere(
      (s) => s.status == ChatsStatus.ready,
    );
    expect(ready.likedMe.single.superLike, isTrue);
    bloc.add(LikeBackPressed(ready.likedMe.single));
    final s = await bloc.stream.firstWhere((s) => s.openChatTick == 1);
    expect(s.openChat!.conversationId, 'conv-z');
    expect(s.openChat!.otherUserId, 'z');
    expect(s.likedMe, isEmpty);
    await bloc.close();
  });
}
