import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_art.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';
import 'package:rasa/features/profile/presentation/widgets/profile_gaps.dart';

/// "Complete your profile first" — Discover only opens for complete profiles.
/// The locked door, how far you are, and a numbered tile per thing left.
class ProfileGate extends StatelessWidget {
  const ProfileGate({
    super.key,
    required this.completion,
    required this.missing,
    required this.onComplete,
  });

  final int completion;
  final List<String> missing;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dating;
    final profileWords = context.l10n.profile;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final muted = text.bodySmall?.copyWith(color: colors.onSurfaceVariant);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.xs,
        AppSpace.page,
        AppSpace.tabBottom,
      ),
      children: [
        Reveal(
          child: ClipRRect(
            borderRadius: AppRadius.lgAll,
            clipBehavior: Clip.antiAliasWithSaveLayer,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: HeatArt(
                    scene: HeatScene.lips,
                    focus: Alignment(0.55, -0.45),
                    zoom: 0.95,
                  ),
                ),
                const Positioned.fill(child: PhotoScrim(strength: 1)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.page,
                    148,
                    AppSpace.page,
                    AppSpace.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        words.gateTitle,
                        style: text.headlineLarge?.copyWith(
                          color: tones.onPhoto,
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Row(
                        children: [
                          HeatRing(
                            key: const Key('discover_gateProgress'),
                            value: completion / 100,
                            size: 52,
                            stroke: 5,
                            child: Icon(
                              Icons.favorite_rounded,
                              size: 20,
                              color: tones.art.champagne,
                            ),
                          ),
                          const SizedBox(width: AppSpace.md),
                          Expanded(
                            child: Text(
                              profileWords.yourProfile,
                              style: text.titleSmall?.copyWith(
                                color: tones.onPhoto,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                          Text(
                            profileWords.percentDone(completion),
                            style: text.titleMedium?.copyWith(
                              color: tones.art.champagne,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Reveal(order: 1, child: Text(words.gateBody, style: muted)),
        if (missing.isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          Text(words.gateMissing, style: text.headlineSmall),
          const SizedBox(height: AppSpace.sm),
          for (final (i, gap) in missing.indexed)
            Reveal(
              order: i + 2,
              child: _GapTile(
                number: i + 1,
                label: profileGapLabel(profileWords, gap),
                onTap: onComplete,
              ),
            ),
        ],
        const SizedBox(height: AppSpace.md),
        PrimaryButton(
          key: const Key('discover_completeProfile'),
          label: words.gateAction,
          onPressed: onComplete,
        ),
        const SizedBox(height: AppSpace.sm),
        Text(words.gateTime, textAlign: TextAlign.center, style: muted),
      ],
    );
  }
}

class _GapTile extends StatelessWidget {
  const _GapTile({
    required this.number,
    required this.label,
    required this.onTap,
  });

  final int number;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: PressScale(
        child: Semantics(
          button: true,
          child: Material(
            color: colors.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.mdAll,
              side: BorderSide(color: colors.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Row(
                children: [
                  Ink(
                    width: 48,
                    decoration: BoxDecoration(gradient: tones.art.fire),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: ExcludeSemantics(
                      child: Text(
                        '$number',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: tones.onPhoto,
                          fontFeatures: const [FontFeature.liningFigures()],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.lg),
                  Expanded(
                    child: Text(label, style: theme.textTheme.titleSmall),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: tones.accentText,
                  ),
                  const SizedBox(width: AppSpace.lg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
