import 'package:equatable/equatable.dart';

class SlotInfo extends Equatable {
  const SlotInfo({required this.time, required this.available});
  final String time; // 'HH:mm'
  final bool available;

  @override
  List<Object?> get props => [time, available];
}

class PriceBreakdown extends Equatable {
  const PriceBreakdown({
    required this.base,
    required this.homeVisitFee,
    required this.plusDiscount,
    required this.coinsUsed,
    required this.taxable,
    required this.gst,
    required this.total,
    required this.gstPercent,
  });

  final int base;
  final int homeVisitFee;
  final int plusDiscount;
  final int coinsUsed;
  final int taxable;
  final int gst;
  final int total;
  final int gstPercent;

  @override
  List<Object?> get props => [base, homeVisitFee, plusDiscount, gst, total];
}

class BookingQuote extends Equatable {
  const BookingQuote({
    required this.price,
    required this.serviceName,
    required this.durationMin,
  });
  final PriceBreakdown price;
  final String serviceName;
  final int durationMin;

  @override
  List<Object?> get props => [price, serviceName, durationMin];
}

class Booking extends Equatable {
  const Booking({
    required this.id,
    required this.code,
    required this.status,
    required this.totalMinor,
  });

  final String id;
  final String code;
  final String status;
  final int totalMinor;

  @override
  List<Object?> get props => [id, code, status];
}
