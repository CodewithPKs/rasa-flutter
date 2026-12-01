import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/dating/domain/entities/dating_entities.dart';
import 'package:rasa/features/dating/domain/repositories/dating_repository.dart';
import 'package:rasa/features/dating/domain/usecases/dating_usecases.dart';
import 'package:rasa/features/dating/presentation/bloc/discover_bloc.dart';
import 'package:rasa/features/profile/domain/entities/my_profile.dart';
import 'package:rasa/features/profile/domain/repositories/my_profile_repository.dart';
import 'package:rasa/features/profile/domain/usecases/my_profile_usecases.dart';

class _FakeProfiles implements MyProfileRepository {
  _FakeProfiles(this.answer);
  Either<Failure, MyProfile?> answer;

  @override
  Future<Either<Failure, MyProfile?>> mine() async => answer;

  @override
  Future<Either<Failure, MyProfile>> save(MyProfile profile) async =>
      Right(profile);
}

class _FakeDating implements DatingRepository {
  Either<Failure, List<DiscoverProfile>> feedAnswer = const Right([
    DiscoverProfile(userId: 'u1', name: 'Isha'),
  ]);
  final List<String?> feedCities = [];

  @override
  Future<Either<Failure, List<DiscoverProfile>>> feed({String? city}) async {
    feedCities.add(city);
    return feedAnswer;
  }

  @override
  Future<Either<Failure, MatchResult>> swipe({
    required String toUser,
    required String type,
  }) async => const Right(MatchResult(matched: false));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final adult = DateTime(DateTime.now().year - 25, 3, 3);
  final complete = MyProfile(
    name: 'Kavya',
    dob: adult,
    gender: 'female',
    photos: const ['p.jpg'],
    bio: 'Hi',
    interests: const ['Cafés', 'Music', 'Books'],
  );

  late _FakeDating dating;

  DiscoverBloc build(Either<Failure, MyProfile?> mine) {
    dating = _FakeDating();
    return DiscoverBloc(
      getFeed: GetDatingFeed(dating),
      swipe: SwipeProfile(dating),
      getMyProfile: GetMyProfile(_FakeProfiles(mine)),
      rewind: RewindSwipe(dating),
    );
  }

  Future<DiscoverState> settle(DiscoverBloc bloc) async {
    await bloc.stream.firstWhere((s) => s.status != DiscoverStatus.loading);
    return bloc.state;
  }

  test('no profile yet → gate at 0% and the feed is never called', () async {
    final bloc = build(const Right(null))
      ..add(const DiscoverRequested(city: 'Indore'));
    final s = await settle(bloc);
    expect(s.status, DiscoverStatus.needsProfile);
    expect(s.completion, 0);
    expect(s.missing, ['basics', 'photo', 'bio', 'vibes']);
    expect(dating.feedCities, isEmpty);
    await bloc.close();
  });

  test(
    'profile without photos/bio → gate lists exactly what is missing',
    () async {
      final bloc = build(Right(complete.copyWith(photos: const [], bio: '')))
        ..add(const DiscoverRequested());
      final s = await settle(bloc);
      expect(s.status, DiscoverStatus.needsProfile);
      expect(s.missing, ['photo', 'bio']);
      await bloc.close();
    },
  );

  test('complete profile → deck loads for the browsing city', () async {
    final bloc = build(Right(complete))
      ..add(const DiscoverRequested(city: 'Bhopal'));
    final s = await settle(bloc);
    expect(s.status, DiscoverStatus.ready);
    expect(s.current?.name, 'Isha');
    expect(dating.feedCities, ['Bhopal']);
    await bloc.close();
  });

  test('server 403 (not discoverable) also shows the gate', () async {
    final bloc = build(Right(complete));
    dating.feedAnswer = Left(
      ServerFailure(errorCode: 'ForbiddenException', code: 403),
    );
    bloc.add(const DiscoverRequested());
    final s = await settle(bloc);
    expect(s.status, DiscoverStatus.needsProfile);
    await bloc.close();
  });

  test('profile lookup failing (offline) is a failure, not a gate', () async {
    final bloc = build(Left(NetworkFailure()))..add(const DiscoverRequested());
    final s = await settle(bloc);
    expect(s.status, DiscoverStatus.failure);
    expect(s.failure, isA<NetworkFailure>());
    await bloc.close();
  });
}
