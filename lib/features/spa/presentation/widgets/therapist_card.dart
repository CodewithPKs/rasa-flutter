import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';

import '../../domain/entities/spa_detail.dart';
import 'therapist_portrait.dart';
import 'therapist_sheet.dart';

/// One therapist on the spa page: a large portrait in a doorway with their
/// name, gender and experience, and what they're best at. A tap opens
/// [TherapistSheet].
class TherapistCard extends StatelessWidget {
  const TherapistCard({
    super.key,
    required this.therapist,
    this.width = 212,
    this.onBook,
  });

  final Therapist therapist;
  final double width;

  /// Passed on to the sheet.
  final VoidCallback? onBook;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final words = context.l10n.spa;
    final t = therapist;
    final meta = [
      ?therapistGender(words, t.gender),
      if (t.experienceYears > 0) words.yearsExperience(t.experienceYears),
    ].join(' · ');

    return PressScale(
      child: Semantics(
        button: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: ArchFrame.radiusFor(width),
            boxShadow: tones.lifted,
          ),
          child: SizedBox(
            width: width,
            height: width * 1.2 + MediaQuery.textScalerOf(context).scale(40),
            child: ArchFrame(
              width: width,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  TherapistPortrait(therapist: t),
                  const PhotoScrim(strength: 0.96),
                  Positioned(
                    left: 18,
                    right: 16,
                    bottom: 18,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                t.name.trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: tones.onPhoto,
                                ),
                              ),
                              if (meta.isNotEmpty)
                                Text(
                                  meta,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: tones.art.champagne,
                                  ),
                                ),
                              if (t.specialities.isNotEmpty)
                                Text(
                                  t.specialities.take(3).join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: tones.onPhoto,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        const FireTile(
                          icon: Icons.arrow_forward_rounded,
                          size: 36,
                          round: true,
                        ),
                      ],
                    ),
                  ),
                  Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () =>
                          TherapistSheet.show(context, t, onBook: onBook),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
