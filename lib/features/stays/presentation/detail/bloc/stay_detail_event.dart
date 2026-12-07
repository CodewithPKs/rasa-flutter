part of 'stay_detail_bloc.dart';

sealed class StayDetailEvent {
  const StayDetailEvent();
}

class StayDetailOpened extends StayDetailEvent {
  const StayDetailOpened(this.stayId);
  final String stayId;
}

class StayDatesPicked extends StayDetailEvent {
  const StayDatesPicked(this.checkIn, this.checkOut);
  final String checkIn;
  final String checkOut;
}

class StayGuestsPicked extends StayDetailEvent {
  const StayGuestsPicked(this.guests);
  final int guests;
}

class StayReservePressed extends StayDetailEvent {
  const StayReservePressed({
    this.note = '',
    this.contact,
    this.description = '',
  });
  final String note;

  /// The guest's phone, prefilled in the payment sheet.
  final String? contact;

  /// What the payment sheet says this is for, in the user's language.
  final String description;
}
