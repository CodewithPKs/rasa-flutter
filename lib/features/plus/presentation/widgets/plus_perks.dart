import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';

/// What Plus adds, two by two: the number large, the perk in words under it.
class PlusPerks extends StatelessWidget {
  const PlusPerks({super.key});

  /// For the perks without a number of their own.
  static const _icons = {
    0: Icons.all_inclusive_rounded,
    2: Icons.replay_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.plus;
    final perks = words.perks;
    final figures = words.perkFigures;

    Widget tile(int i) => Expanded(
      child: i < perks.length
          ? Reveal(
              order: i + 1,
              child: _Perk(
                text: perks[i],
                figure: figures.elementAtOrNull(i) ?? '',
                icon: _icons[i] ?? Icons.favorite_rounded,
                // A checkerboard of fire and wine.
                hot: i % 4 == 0 || i % 4 == 3,
              ),
            )
          : const SizedBox.shrink(),
    );

    return Column(
      children: [
        for (var i = 0; i < perks.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [tile(i), const SizedBox(width: 10), tile(i + 1)],
              ),
            ),
          ),
      ],
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk({
    required this.text,
    required this.figure,
    required this.icon,
    required this.hot,
  });

  final String text;
  final String figure;

  /// Shown when there is no [figure].
  final IconData icon;
  final bool hot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    return ClipRRect(
      borderRadius: AppRadius.mdAll,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: art.wine,
          gradient: hot ? art.fire : null,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: HeatPattern(
                color: hot
                    ? tones.onPhoto.withValues(alpha: 0.16)
                    : art.pink.withValues(alpha: 0.36),
                gap: 14,
                lips: 40,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: SizedBox(
                      height: 42,
                      child: FittedBox(
                        child: figure.isEmpty
                            ? Icon(icon, size: 36, color: art.champagne)
                            : Text(
                                figure,
                                style: theme.displayMedium?.copyWith(
                                  height: 1.05,
                                  color: art.champagne,
                                  fontFeatures: const [
                                    FontFeature.liningFigures(),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    text,
                    style: theme.titleSmall?.copyWith(color: tones.onPhoto),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
