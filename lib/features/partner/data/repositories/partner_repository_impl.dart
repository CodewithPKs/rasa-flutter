import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/repositories/partner_repository.dart';
import '../datasources/partner_remote_data_source.dart';

class PartnerRepositoryImpl implements PartnerRepository {
  PartnerRepositoryImpl({required PartnerRemoteDataSource remote})
    : _remote = remote;
  final PartnerRemoteDataSource _remote;

  @override
  Future<Either<Failure, Unit>> listSpa(ListSpaInput i) async {
    try {
      await _remote.apply(
        businessName: i.businessName,
        contactName: i.contactName,
        phone: i.businessPhone,
      );
      final spaId = await _remote.createSpa({
        'name': i.spaName,
        'city': i.city,
        'area': i.area,
        'addressLine': i.addressLine,
        'lng': i.lng,
        'lat': i.lat,
        'licenceNo': i.licenceNo,
        'homeVisitAvailable': i.homeVisit,
      });
      if (spaId.isEmpty) {
        return Left(
          ServerFailure(
            errorCode: 'no_spa',
            message: 'Could not create the spa.',
            code: 0,
          ),
        );
      }
      await _remote.addService(spaId, {
        'name': i.serviceName,
        'category': i.serviceCategory,
        'durationMin': i.serviceDurationMin,
        'price': i.servicePriceRupees,
      });
      await _remote.submitSpa(spaId);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? 'Could not list the spa.',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }
}
