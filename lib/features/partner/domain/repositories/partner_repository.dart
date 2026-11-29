import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

/// Everything a spa owner needs to list their venue, in one call.
class ListSpaInput {
  const ListSpaInput({
    required this.businessName,
    required this.contactName,
    required this.businessPhone,
    required this.spaName,
    required this.city,
    required this.area,
    required this.addressLine,
    required this.licenceNo,
    required this.lng,
    required this.lat,
    required this.homeVisit,
    required this.serviceName,
    required this.serviceCategory,
    required this.serviceDurationMin,
    required this.servicePriceRupees,
  });

  final String businessName;
  final String contactName;
  final String businessPhone;
  final String spaName;
  final String city;
  final String area;
  final String addressLine;
  final String licenceNo;
  final double lng;
  final double lat;
  final bool homeVisit;
  final String serviceName;
  final String serviceCategory;
  final int serviceDurationMin;
  final int servicePriceRupees;
}

abstract interface class PartnerRepository {
  /// Applies as a partner (if needed), creates the spa, adds the first service,
  /// and submits it for review. Returns unit on success.
  Future<Either<Failure, Unit>> listSpa(ListSpaInput input);
}
