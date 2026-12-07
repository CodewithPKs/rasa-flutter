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
  const PlusSubscribePressed({this.contact, required this.describePayment});
  final String? contact;

  /// What the payment sheet says the payment is for, given the chosen
  /// plan's id. The page passes it in the app language.
  final String Function(String plan) describePayment;
}
