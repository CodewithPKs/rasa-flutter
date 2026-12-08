import 'dart:math';

import '../../domain/entities/plus_entities.dart';

/// An amount in paise as whole rupees, e.g. `₹49`.
String plusPrice(int minor) => '₹${(minor / 100).round()}';

/// What a plan costs per 30 days, in paise.
int plusPerMonth(PlusPlan plan) => plan.days >= 30
    ? (plan.priceMinor / (plan.days / 30)).round()
    : plan.priceMinor;

/// How many percent cheaper per month [plan] is than the dearest of [all],
/// rounded down so it never promises too much. Plans under a month are left
/// out: their price is not a monthly one.
int plusSaving(PlusPlan plan, List<PlusPlan> all) {
  final monthly = [
    for (final p in all)
      if (p.days >= 30) plusPerMonth(p),
  ];
  if (plan.days < 30 || monthly.isEmpty) return 0;
  final dearest = monthly.reduce(max);
  if (dearest <= 0) return 0;
  return (100 * (dearest - plusPerMonth(plan)) / dearest).floor();
}
