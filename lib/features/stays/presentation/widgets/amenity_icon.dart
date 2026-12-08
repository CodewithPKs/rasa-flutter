import 'package:flutter/material.dart';

import '../../domain/entities/stay_entities.dart';

/// The icon of an amenity, as a listing shows it and as a host ticks it; null
/// is one this app doesn't know.
IconData amenityIcon(StayAmenity? amenity) => switch (amenity) {
  StayAmenity.wifi => Icons.wifi_rounded,
  StayAmenity.ac => Icons.ac_unit_rounded,
  StayAmenity.kitchen => Icons.soup_kitchen_outlined,
  StayAmenity.parking => Icons.local_parking_rounded,
  StayAmenity.tv => Icons.tv_rounded,
  StayAmenity.washingMachine => Icons.local_laundry_service_outlined,
  StayAmenity.hotWater => Icons.shower_outlined,
  StayAmenity.powerBackup => Icons.power_outlined,
  StayAmenity.workspace => Icons.desk_outlined,
  StayAmenity.balcony => Icons.balcony_outlined,
  StayAmenity.fridge => Icons.kitchen_outlined,
  StayAmenity.lift => Icons.elevator_outlined,
  null => Icons.check_rounded,
};
