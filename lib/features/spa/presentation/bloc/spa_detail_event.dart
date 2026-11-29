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
  const SpaBookPressed({this.contact, this.addressLine});
  final String? contact;
  final String? addressLine;
}
