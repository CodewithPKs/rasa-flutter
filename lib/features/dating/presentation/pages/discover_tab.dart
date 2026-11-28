import 'package:flutter/material.dart';

import '../../../shell/presentation/widgets/coming_soon.dart';

class DiscoverTab extends StatelessWidget {
  const DiscoverTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoon(
      title: 'Discover 💘',
      icon: Icons.favorite_rounded,
      blurb:
          'Swipe, match and chat with verified people near you. Building this screen next.',
    );
  }
}
