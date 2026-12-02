import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/safety_entities.dart';
import '../repositories/safety_repository.dart';

class ReportUser implements UseCase<Unit, ReportParams> {
  const ReportUser(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, Unit>> call(ReportParams p) => _r.report(
    targetUserId: p.targetUserId,
    reason: p.reason,
    context: p.context,
    details: p.details,
    contextId: p.contextId,
    alsoBlock: p.alsoBlock,
  );
}

class ReportParams {
  const ReportParams({
    required this.targetUserId,
    required this.reason,
    required this.context,
    this.details = '',
    this.contextId,
    this.alsoBlock = true,
  });
  final String targetUserId;
  final ReportReason reason;
  final ReportContext context;
  final String details;
  final String? contextId;
  final bool alsoBlock;
}

class BlockUser implements UseCase<Unit, String> {
  const BlockUser(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, Unit>> call(String userId) => _r.block(userId);
}

class UnblockUser implements UseCase<Unit, String> {
  const UnblockUser(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, Unit>> call(String userId) => _r.unblock(userId);
}

class GetBlockedUsers implements UseCase<List<BlockedUser>, NoParams> {
  const GetBlockedUsers(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, List<BlockedUser>>> call(NoParams _) => _r.blocked();
}

class GetTrustedContacts implements UseCase<List<TrustedContact>, NoParams> {
  const GetTrustedContacts(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, List<TrustedContact>>> call(NoParams _) =>
      _r.trustedContacts();
}

class SaveTrustedContacts
    implements UseCase<List<TrustedContact>, List<TrustedContact>> {
  const SaveTrustedContacts(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, List<TrustedContact>>> call(
    List<TrustedContact> contacts,
  ) => _r.saveTrustedContacts(contacts);
}

class GetSosLocation implements UseCase<SosLocation?, NoParams> {
  const GetSosLocation(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, SosLocation?>> call(NoParams _) => _r.sosLocation();
}

class RaiseSos implements UseCase<SosReceipt, SosParams> {
  const RaiseSos(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, SosReceipt>> call(SosParams p) => _r.raiseSos(
    location: p.location,
    context: p.context,
    contextId: p.contextId,
  );
}

class SosParams {
  const SosParams({
    this.location,
    this.context = 'safety_center',
    this.contextId,
  });
  final SosLocation? location;
  final String context;
  final String? contextId;
}

class GetPrivacy implements UseCase<PrivacySettings, NoParams> {
  const GetPrivacy(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, PrivacySettings>> call(NoParams _) => _r.privacy();
}

class PrivacySwitchParams {
  const PrivacySwitchParams(this.which, {required this.on});
  final PrivacySwitch which;
  final bool on;
}

class SetPrivacySwitch implements UseCase<Unit, PrivacySwitchParams> {
  const SetPrivacySwitch(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, Unit>> call(PrivacySwitchParams p) =>
      _r.setPrivacySwitch(p.which, on: p.on);
}

class HideFromContacts implements UseCase<int, NoParams> {
  const HideFromContacts(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, int>> call(NoParams _) => _r.hideFromContacts();
}

class StopHidingFromContacts implements UseCase<int, NoParams> {
  const StopHidingFromContacts(this._r);
  final SafetyRepository _r;
  @override
  Future<Either<Failure, int>> call(NoParams _) => _r.stopHidingFromContacts();
}
