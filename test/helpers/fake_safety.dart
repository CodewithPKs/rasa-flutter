import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/features/safety/domain/entities/safety_entities.dart';
import 'package:rasa/features/safety/domain/repositories/safety_repository.dart';

/// In-memory [SafetyRepository]. Set the `*Answer` fields to steer a test.
class FakeSafetyRepository implements SafetyRepository {
  List<TrustedContact> contacts = const [
    TrustedContact(name: 'Mummy', phone: '919876543210'),
  ];
  List<BlockedUser> blockedPeople = const [
    BlockedUser(userId: 'u9', name: 'Rahul'),
  ];
  SosLocation? location = const SosLocation(lat: 23.2599, lng: 77.4126);
  Failure? sosFailure;
  Failure? reportFailure;
  Failure? saveFailure;

  final List<String> reported = [];
  final List<String> blockedIds = [];
  final List<String> unblocked = [];
  final List<SosLocation?> sosSent = [];

  @override
  Future<Either<Failure, Unit>> report({
    required String targetUserId,
    required ReportReason reason,
    required ReportContext context,
    String details = '',
    String? contextId,
    bool alsoBlock = true,
  }) async {
    if (reportFailure != null) return Left(reportFailure!);
    reported.add('$targetUserId:${reason.apiValue}:${context.apiValue}');
    if (alsoBlock) blockedIds.add(targetUserId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> block(String userId) async {
    blockedIds.add(userId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> unblock(String userId) async {
    unblocked.add(userId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<BlockedUser>>> blocked() async =>
      Right(blockedPeople);

  @override
  Future<Either<Failure, List<TrustedContact>>> trustedContacts() async =>
      Right(contacts);

  @override
  Future<Either<Failure, List<TrustedContact>>> saveTrustedContacts(
    List<TrustedContact> list,
  ) async {
    if (saveFailure != null) return Left(saveFailure!);
    // The server normalises numbers to digits.
    contacts = [
      for (final c in list)
        TrustedContact(
          name: c.name,
          phone: c.phone.replaceAll(RegExp(r'\D'), ''),
        ),
    ];
    return Right(contacts);
  }

  @override
  Future<Either<Failure, SosLocation?>> sosLocation() async => Right(location);

  PrivacySettings privacySettings = const PrivacySettings();
  Failure? privacyFailure;
  Failure? switchFailure;

  /// The numbers "in the phone"; null = the person declined access.
  List<String>? phoneContacts = const ['+91 98765 43210', '98111 22233'];
  Failure? contactsFailure;
  final List<String> switchesSent = [];

  @override
  Future<Either<Failure, PrivacySettings>> privacy() async =>
      privacyFailure != null ? Left(privacyFailure!) : Right(privacySettings);

  @override
  Future<Either<Failure, Unit>> setPrivacySwitch(
    PrivacySwitch which, {
    required bool on,
  }) async {
    switchesSent.add('${which.apiField}=$on');
    if (switchFailure != null) return Left(switchFailure!);
    privacySettings = privacySettings.withSwitch(which, on: on);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, int>> hideFromContacts() async {
    if (contactsFailure != null) return Left(contactsFailure!);
    final n = phoneContacts?.length ?? 0;
    privacySettings = privacySettings.copyWith(hiddenContacts: n);
    return Right(n);
  }

  @override
  Future<Either<Failure, int>> stopHidingFromContacts() async {
    privacySettings = privacySettings.copyWith(hiddenContacts: 0);
    return const Right(0);
  }

  @override
  Future<Either<Failure, SosReceipt>> raiseSos({
    SosLocation? location,
    String context = 'safety_center',
    String? contextId,
  }) async {
    sosSent.add(location);
    if (sosFailure != null) return Left(sosFailure!);
    return Right(SosReceipt(id: 'sos1', contacts: contacts));
  }
}

/// Records what the app asked other apps to do; [ok] decides if they "opened".
class FakeExternalActions implements ExternalActions {
  bool ok = true;
  final List<String> calls = [];
  final List<String> texts = [];
  final List<String> whatsApps = [];
  final List<String> shares = [];

  @override
  Future<bool> call(String number) async {
    calls.add(number);
    return ok;
  }

  @override
  Future<bool> sms(List<String> numbers, String body) async {
    texts.add('${numbers.join(',')}|$body');
    return ok;
  }

  @override
  Future<bool> whatsApp(String phone, String body) async {
    whatsApps.add('$phone|$body');
    return ok;
  }

  @override
  Future<bool> openUrl(String url) async => ok;

  @override
  Future<void> share(String text, {String? subject}) async => shares.add(text);
}
