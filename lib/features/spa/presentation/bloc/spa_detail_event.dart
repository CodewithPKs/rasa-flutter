part of 'spa_detail_bloc.dart';

sealed class SpaDetailEvent {
  const SpaDetailEvent();
}

class SpaDetailRequested extends SpaDetailEvent {
  const SpaDetailRequested(this.spaId);
  final String spaId;
}

class SpaServiceSelected extends SpaDetailEvent {
  const SpaServiceSelected(this.index);
  final int index;
}

class SpaModeSelected extends SpaDetailEvent {
  const SpaModeSelected(this.mode); // 'at_spa' | 'at_home'
  final String mode;
}

class SpaPrefSelected extends SpaDetailEvent {
  const SpaPrefSelected(this.pref); // 'any' | 'female' | 'male'
  final String pref;
}

class SpaDaySelected extends SpaDetailEvent {
  const SpaDaySelected(this.index);
  final int index;
}

class SpaSlotSelected extends SpaDetailEvent {
  const SpaSlotSelected(this.time);
  final String time;
}

class SpaBookPressed extends SpaDetailEvent {
  const SpaBookPressed({
    this.contact,
    this.addressLine,
    required this.describePayment,
  });
  final String? contact;
  final String? addressLine;

  /// What the payment sheet says the payment is for, given the new
  /// booking's code. The page passes it in the app language.
  final String Function(String bookingCode) describePayment;
}
