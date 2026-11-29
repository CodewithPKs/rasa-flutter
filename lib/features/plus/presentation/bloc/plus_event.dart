part of 'plus_bloc.dart';

sealed class PlusEvent {
  const PlusEvent();
}

class PlusRequested extends PlusEvent {
  const PlusRequested();
}

class PlusPlanSelected extends PlusEvent {
  const PlusPlanSelected(this.index);
  final int index;
}

class PlusSubscribePressed extends PlusEvent {
  const PlusSubscribePressed({this.contact});
  final String? contact;
}
