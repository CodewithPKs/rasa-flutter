import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/entities/booking.dart';
import '../../domain/entities/spa.dart';
import '../../domain/entities/spa_detail.dart';

/// [child], filled with placeholder values, as a quiet loading shape.
class SpaSkeleton extends StatelessWidget {
  const SpaSkeleton({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Skeletonizer(
      enabled: enabled,
      effect: PulseEffect(
        from: colors.surfaceContainerHigh,
        to: colors.surfaceContainerHighest,
      ),
      child: child,
    );
  }
}

const Spa placeholderSpa = Spa(
  id: '',
  name: 'Name of the spa',
  description:
      'A few lines about the spa, its rooms and the people who work there, '
      'the way the owner wrote them.',
  city: 'City',
  area: 'Area name',
  addressLine: '',
  photos: [],
  homeVisitAvailable: false,
  coupleFriendly: false,
  licenceVerified: true,
  ratingAvg: 4.5,
  ratingCount: 10,
  licenceNo: 'LICENCE-1',
);

const SpaDetail placeholderSpaDetail = SpaDetail(
  spa: placeholderSpa,
  services: [
    SpaService(
      id: '1',
      name: 'Name of a service',
      category: '',
      durationMin: 60,
      priceMinor: 100000,
      homeVisitAvailable: false,
    ),
    SpaService(
      id: '2',
      name: 'Another service',
      category: '',
      durationMin: 60,
      priceMinor: 100000,
      homeVisitAvailable: false,
    ),
  ],
  therapists: [],
);

const List<SlotInfo> placeholderSlots = [
  SlotInfo(time: '10:00', available: true),
  SlotInfo(time: '10:30', available: true),
  SlotInfo(time: '11:00', available: true),
  SlotInfo(time: '13:00', available: true),
  SlotInfo(time: '13:30', available: true),
  SlotInfo(time: '14:00', available: true),
];
