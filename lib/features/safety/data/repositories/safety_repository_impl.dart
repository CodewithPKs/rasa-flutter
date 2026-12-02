import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/safety_entities.dart';
import '../../domain/failures/safety_failures.dart';
import '../../domain/repositories/safety_repository.dart';
import '../datasources/safety_remote_data_source.dart';
import '../models/safety_models.dart';

class SafetyRepositoryImpl implements SafetyRepository {
  SafetyRepositoryImpl({required SafetyRemoteDataSource remote})
    : _remote = remote;
  final SafetyRemoteDataSource _remote;

  /// Safety screens show the server's own message (it is written for people).
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? 'Something went wrong.',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> report({
    required String targetUserId,
    required ReportReason reason,
    required ReportContext context,
    String details = '',
    String? contextId,
    bool alsoBlock = true,
  }) => _guard(() async {
    await _remote.report({
      'targetUserId': targetUserId,
      'reason': reason.apiValue,
      'contextType': context.apiValue,
      if (details.trim().isNotEmpty) 'details': details.trim(),
      if (contextId != null && contextId.isNotEmpty) 'contextId': contextId,
      'alsoBlock': alsoBlock,
    });
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> block(String userId) => _guard(() async {
    await _remote.block(userId);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> unblock(String userId) => _guard(() async {
    await _remote.unblock(userId);
    return unit;
  });

  @override
  Future<Either<Failure, List<BlockedUser>>> blocked() => _guard(
    () async => (await _remote.blocked()).map((m) => m.toEntity()).toList(),
  );

  @override
  Future<Either<Failure, List<TrustedContact>>> trustedContacts() => _guard(
    () async =>
        (await _remote.trustedContacts()).map((m) => m.toEntity()).toList(),
  );

  @override
  Future<Either<Failure, List<TrustedContact>>> saveTrustedContacts(
    List<TrustedContact> contacts,
  ) => _guard(
    () async => (await _remote.saveTrustedContacts(
      contacts.map(TrustedContactModel.fromEntity).toList(),
    )).map((m) => m.toEntity()).toList(),
  );

  @override
  Future<Either<Failure, SosLocation?>> sosLocation() async {
    final pos = await _remote.currentPosition();
    return Right(pos == null ? null : SosLocation(lat: pos.lat, lng: pos.lng));
  }

  @override
  Future<Either<Failure, SosReceipt>> raiseSos({
    SosLocation? location,
    String context = 'safety_center',
    String? contextId,
  }) => _guard(
    () async => (await _remote.raiseSos({
      if (location != null) 'lat': location.lat,
      if (location != null) 'lng': location.lng,
      'context': context,
      if (contextId != null && contextId.isNotEmpty) 'contextId': contextId,
    })).toEntity(),
  );

  @override
  Future<Either<Failure, PrivacySettings>> privacy() => _guard(() async {
    final p = await _remote.profilePrivacy();
    final hidden = await _remote.hiddenContacts();
    if (p == null) {
      return PrivacySettings(hasProfile: false, hiddenContacts: hidden);
    }
    return PrivacySettings(
      hidePhotosUntilMatch: p['hidePhotosUntilMatch'] == true,
      incognito: p['incognito'] == true,
      firstMoveOnly: p['firstMoveOnly'] == true,
      verifiedOnly: p['verifiedOnly'] == true,
      hiddenContacts: hidden,
    );
  });

  @override
  Future<Either<Failure, Unit>> setPrivacySwitch(
    PrivacySwitch which, {
    required bool on,
  }) => _guard(() async {
    await _remote.savePrivacy({which.apiField: on});
    return unit;
  });

  @override
  Future<Either<Failure, int>> hideFromContacts() async {
    final List<String>? numbers;
    try {
      numbers = await _remote.deviceContactNumbers();
    } catch (_) {
      return Left(NoContactsFailure());
    }
    if (numbers == null) return Left(ContactsPermissionFailure());
    if (numbers.isEmpty) return Left(NoContactsFailure());
    return _guard(() => _remote.setHiddenContacts(numbers!));
  }

  @override
  Future<Either<Failure, int>> stopHidingFromContacts() =>
      _guard(() => _remote.setHiddenContacts(const []));
}
