import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';

import '../../domain/entities/my_profile.dart';
import 'profile_gaps.dart';

/// What the profile still needs, in two lines; the ring around the portrait
/// shows how far it is. Shown only until the profile is at 100%.
class MeCompletion extends StatelessWidget {
  const MeCompletion({super.key, required this.profile, required this.onTap});

  final MyProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final words = context.l10n.profile;
    final live = profile.isComplete;
    return Semantics(
      button: true,
      child: AppCard(
        key: const Key('me_completion'),
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpace.md,
              children: [
                Text(
                  live
                      ? words.profileLive
                      : words.profilePercentDone(profile.completion),
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  live ? words.polishProfile : words.completeIt,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppTones.of(context).accentText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              live
                  ? words.liveAddPrompt
                  : words.toUnlockDiscover(
                      profile.missing
                          .map((m) => profileGapLabel(words, m))
                          .join(' · '),
                    ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
