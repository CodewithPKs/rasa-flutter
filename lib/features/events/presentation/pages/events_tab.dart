import 'package:flutter/material.dart';

import '../../../shell/presentation/widgets/coming_soon.dart';

class EventsTab extends StatelessWidget {
  const EventsTab({super.key, required this.city});
  final String city;

  @override
  Widget build(BuildContext context) {
    return const ComingSoon(
      title: 'Party scene 🎉',
      icon: Icons.confirmation_number_rounded,
      blurb:
          'Ticketed meetups and parties at licensed venues, with ID checks. Building this screen next.',
    );
  }
}
