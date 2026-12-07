import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/features/location/data/datasources/device_location_source.dart';
import 'package:rasa/features/location/data/datasources/location_local_data_source.dart';
import 'package:rasa/features/location/data/datasources/location_remote_data_source.dart';
import 'package:rasa/features/location/data/repositories/location_repository_impl.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/domain/failures/location_failures.dart';
import 'package:rasa/features/location/domain/repositories/location_repository.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/utils/location_label.dart';

class _FakeRepo implements LocationRepository {
  UserLocation? stored;
  Either<Failure, UserLocation> detectAnswer = Right(
    UserLocation.fromGps(22.75, 75.89),
  );

  @override
  Future<UserLocation?> saved() async => stored;

  @override
  Future<Either<Failure, UserLocation>> detect() async => detectAnswer;

  @override
  Future<Either<Failure, UserLocation>> save(UserLocation location) async {
    stored = location;
    return Right(location);
  }
}

class _Device implements DeviceLocationSource {
  _Device(this.run);
  final Future<({double lat, double lng})> Function() run;
  @override
  Future<({double lat, double lng})> current() => run();
}

class _Local implements LocationLocalDataSource {
  UserLocation? value;
  @override
  UserLocation? read() => value;
  @override
  Future<void> write(UserLocation location) async => value = location;
}

class _Remote implements LocationRemoteDataSource {
  bool fail = false;
  final List<UserLocation> synced = [];
  @override
  Future<void> sync(UserLocation location) async {
    if (fail) throw Exception('offline');
    synced.add(location);
  }
}

/// What the chip shows for [l], in English unless [strings] says otherwise.
String labelOf(UserLocation l, [AppStrings? strings]) => locationLabel(
  (strings ?? AppStrings.english).location,
  LocationState(location: l),
);

void main() {
  group('UserLocation', () {
    test('a GPS fix in Indore keeps the exact spot and says "Near you"', () {
      final l = UserLocation.fromGps(22.75, 75.89);
      expect(l.city, 'Indore');
      expect(l.lat, 22.75);
      expect(l.isGps, isTrue);
      expect(labelOf(l), AppStrings.english.location.nearYou('Indore'));
      expect(labelOf(l), 'Near you · Indore');
      expect(labelOf(l, AppStrings.hinglish), 'Tere paas · Indore');
    });

    test('a fix near Bhopal picks Bhopal', () {
      expect(UserLocation.fromGps(23.25, 77.40).city, 'Bhopal');
    });

    test('all over India: a fix in Mumbai is Mumbai, with the exact spot', () {
      final l = UserLocation.fromGps(19.07, 72.87);
      expect(l.city, 'Mumbai');
      expect(l.outsideCoverage, isFalse);
      expect(l.isGps, isTrue);
    });

    test('outside India falls back to the nearest city centre', () {
      final l = UserLocation.fromGps(25.20, 55.27); // Dubai
      expect(l.outsideCoverage, isTrue);
      expect(kLiveCities.map((c) => c.name), contains(l.city));
      expect(labelOf(l), l.city);
    });

    test('every city is pickable, names are unique and spelled once', () {
      final names = kRasaCities.map((c) => c.name).toList();
      expect(names.toSet().length, names.length);
      expect(kLiveCities.length, kRasaCities.length);
      expect(names, containsAll(['Indore', 'Bhopal', 'Delhi', 'Kochi']));
      expect(cityNamed('Indore')?.state, 'Madhya Pradesh');
      expect(cityNamed('Atlantis'), isNull);
    });

    test('a picked city is not GPS', () {
      final l = UserLocation.ofCity(kLiveCities.last);
      expect(l.isGps, isFalse);
      expect(labelOf(l), kLiveCities.last.name);
      expect(labelOf(l, AppStrings.hinglish), kLiveCities.last.name);
    });
  });

  group('LocationRepositoryImpl', () {
    test('maps device exceptions to failures', () async {
      Future<Failure?> failureFor(Object e) async {
        final repo = LocationRepositoryImpl(
          device: _Device(() async => throw e),
          local: _Local(),
          remote: _Remote(),
        );
        return (await repo.detect()).getLeft().toNullable();
      }

      final denied = await failureFor(
        const LocationPermissionException(permanently: true),
      );
      expect(denied, isA<LocationPermissionFailure>());
      expect((denied! as LocationPermissionFailure).permanently, isTrue);
      expect(
        await failureFor(const LocationServiceOffException()),
        isA<LocationServiceOffFailure>(),
      );
      expect(
        await failureFor(const LocationUnavailableException()),
        isA<LocationUnavailableFailure>(),
      );
    });

    test(
      'save keeps the device copy even when the account sync fails',
      () async {
        final local = _Local();
        final remote = _Remote()..fail = true;
        final repo = LocationRepositoryImpl(
          device: _Device(() async => (lat: 0.0, lng: 0.0)),
          local: local,
          remote: remote,
        );
        final loc = UserLocation.ofCity(kLiveCities.first);
        final res = await repo.save(loc);
        expect(res.isRight(), isTrue);
        expect(local.value, loc);
        expect(await repo.saved(), loc);
      },
    );
  });

  group('LocationBloc', () {
    late _FakeRepo repo;
    LocationBloc build() => LocationBloc(
      getSaved: GetSavedLocation(repo),
      detect: DetectLocation(repo),
      save: SaveLocation(repo),
    );

    setUp(() => repo = _FakeRepo());

    test('nothing saved → none (onboarding shows)', () async {
      final bloc = build()..add(const LocationStarted());
      final s = await bloc.stream.first;
      expect(s.status, LocationStatus.none);
      await bloc.close();
    });

    test('saved location is restored → ready', () async {
      repo.stored = UserLocation.ofCity(kLiveCities.last);
      final bloc = build()..add(const LocationStarted());
      final s = await bloc.stream.first;
      expect(s.status, LocationStatus.ready);
      expect(s.city, kLiveCities.last.name);
      await bloc.close();
    });

    test('picking a city saves it and becomes ready', () async {
      final bloc = build()..add(LocationCityChosen(kLiveCities.last));
      final s = await bloc.stream.firstWhere(
        (s) => s.status == LocationStatus.ready,
      );
      expect(s.city, kLiveCities.last.name);
      expect(repo.stored?.city, kLiveCities.last.name);
      await bloc.close();
    });

    test('GPS denied → a one-shot failure, status unchanged', () async {
      repo.detectAnswer = Left(LocationPermissionFailure());
      final bloc = build()..add(const LocationDetectRequested());
      final s = await bloc.stream.firstWhere((s) => !s.detecting);
      expect(s.failure, isA<LocationPermissionFailure>());
      expect(s.tick, 1);
      expect(s.status, LocationStatus.unknown);
      expect(repo.stored, isNull);
      await bloc.close();
    });

    test('GPS success saves the detected spot', () async {
      final bloc = build()..add(const LocationDetectRequested());
      final s = await bloc.stream.firstWhere(
        (s) => s.status == LocationStatus.ready,
      );
      expect(s.location?.isGps, isTrue);
      expect(repo.stored, s.location);
      await bloc.close();
    });
  });
}
