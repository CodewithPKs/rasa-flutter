import 'package:equatable/equatable.dart';

class PlusPlan extends Equatable {
  const PlusPlan({
    required this.plan,
    required this.priceMinor,
    required this.days,
    required this.label,
  });
  final String plan; // monthly | quarterly | yearly
  final int priceMinor;
  final int days;
  final String label;
  @override
  List<Object?> get props => [plan, priceMinor, days];
}
