import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/heat_banner.dart';
import 'package:rasa/core/widgets/rasa_mark.dart';

/// The one mention of Rasa Plus on the Profile tab.
class MePlusBanner extends StatelessWidget {
  const MePlusBanner({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.profile;
    return HeatBanner(
      tapKey: const Key('me_plus'),
      hot: true,
      title: words.plusTitle,
      body: words.plusSubtitle,
      badge: RasaMark(size: 64, color: AppTones.of(context).art.champagne),
      onTap: onTap,
    );
  }
}
