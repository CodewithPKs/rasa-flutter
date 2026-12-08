import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';
import 'package:rasa/core/widgets/ticket_border.dart';

/// The organiser pass as the thing itself: the price on a stub of fire, the
/// promise on a photo of the night.
class OrganiserPassCard extends StatelessWidget {
  const OrganiserPassCard({super.key});

  static const double _stub = 108;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    const shape = TicketBorder(stub: _stub, radius: AppRadius.lg, notch: 12);
    return DecoratedBox(
      decoration: ShapeDecoration(shape: shape, shadows: tones.glow),
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: shape),
        child: Stack(
          children: [
            Positioned.fill(
              left: _stub,
              child: Image.asset(
                AppAssets.rooftopPhoto,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            const Positioned.fill(
              left: _stub,
              child: PhotoScrim(strength: 0.95),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 232),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: _stub,
                      decoration: BoxDecoration(gradient: tones.art.fire),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: HeatPattern(
                              color: tones.onPhoto.withValues(alpha: 0.2),
                              focus: Alignment.bottomLeft,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                words.passPrice,
                                textScaler: TextScaler.noScaling,
                                style: text.displayLarge?.copyWith(
                                  fontSize: 60,
                                  height: 1,
                                  color: tones.onPhoto,
                                  fontFeatures: const [
                                    FontFeature.liningFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpace.xs),
                              Text(
                                words.passLength,
                                style: text.labelLarge?.copyWith(
                                  color: tones.art.champagne,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpace.page),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: Text(
                            words.passTitle,
                            style: text.headlineLarge?.copyWith(
                              color: tones.onPhoto,
                              height: 1.1,
                              fontFeatures: const [FontFeature.liningFigures()],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the pass gives, two tiles in a row.
class OrganiserPerks extends StatelessWidget {
  const OrganiserPerks({super.key, required this.perks});

  final List<String> perks;

  static const _icons = [
    Icons.all_inclusive_rounded,
    Icons.sell_rounded,
    Icons.campaign_rounded,
    Icons.verified_user_rounded,
  ];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < perks.length; i += 2) ...[
        if (i > 0) const SizedBox(height: AppSpace.md),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final j in [i, if (i + 1 < perks.length) i + 1]) ...[
                if (j > i) const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Reveal(
                    order: j + 2,
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FireTile(icon: _icons[j % _icons.length]),
                          const SizedBox(height: AppSpace.md),
                          Text(
                            perks[j],
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}
