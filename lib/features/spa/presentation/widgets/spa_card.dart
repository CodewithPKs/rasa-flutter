import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../domain/entities/spa.dart';

String _km(Spa s) =>
    s.distanceKm == null ? '' : ' · ${s.distanceKm!.toStringAsFixed(1)} km';

Widget _rating(BuildContext context, Spa s) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    const Icon(Icons.star_rounded, size: 15, color: AppColors.star),
    const SizedBox(width: 3),
    Text(
      s.ratingAvg > 0
          ? s.ratingAvg.toStringAsFixed(1)
          : context.l10n.spa.ratingNew,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 13,
        color: AppColors.fg,
      ),
    ),
  ],
);

/// Horizontal "spa near you" card (prototype `.spa-c`).
class SpaMiniCard extends StatelessWidget {
  const SpaMiniCard({super.key, required this.spa, this.onTap, this.seed = 0});
  final Spa spa;
  final VoidCallback? onTap;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      child: MelaCard(
        onTap: onTap,
        clip: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArtImage(
              url: spa.firstPhoto,
              seed: seed,
              icon: Icons.spa_rounded,
              height: 128,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spa.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.fg,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${spa.area}${_km(spa)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _rating(context, spa),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-width spa row (prototype spa list item).
class SpaListCard extends StatelessWidget {
  const SpaListCard({super.key, required this.spa, this.onTap, this.seed = 0});
  final Spa spa;
  final VoidCallback? onTap;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.spa;
    return MelaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ArtImage(
            url: spa.firstPhoto,
            seed: seed,
            icon: Icons.spa_rounded,
            width: 84,
            height: 84,
            radius: 12,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  spa.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.fg,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${spa.area}${_km(spa)} · ${words.reviewCount(spa.ratingCount)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    // Only once a person at Rasa checked the licence document.
                    if (spa.licenceVerified)
                      MelaPill(
                        label: words.licensed,
                        icon: Icons.verified_user_rounded,
                        tone: PillTone.leaf,
                      ),
                    if (spa.homeVisitAvailable)
                      MelaPill(label: words.homeVisit, tone: PillTone.gold),
                  ],
                ),
                const SizedBox(height: 8),
                _rating(context, spa),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
