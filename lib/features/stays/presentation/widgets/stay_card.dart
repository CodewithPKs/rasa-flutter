import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../domain/entities/stay_entities.dart';
import 'stay_format.dart';

/// A home in the list: photo, title, place, price a night, a few honest tags.
class StayCardTile extends StatelessWidget {
  const StayCardTile({super.key, required this.stay, required this.onTap});
  final StayCard stay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MelaCard(
      key: Key('stayCard_${stay.id}'),
      onTap: onTap,
      clip: true,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 170,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ArtImage(
                  url: stay.photos.isEmpty ? null : stay.photos.first,
                  seed: stay.title.length,
                  icon: Icons.house_rounded,
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: MelaPill(
                    label: stay.kind.label,
                    icon: stay.kind == StayKind.entireHome
                        ? Icons.home_rounded
                        : Icons.bed_rounded,
                    tone: PillTone.glass,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        stay.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.fg,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (stay.ratingCount > 0) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.star,
                        size: 16,
                      ),
                      Text(
                        stay.ratingAvg.toStringAsFixed(1),
                        style: const TextStyle(color: AppColors.fg),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    stay.place,
                    if (stay.distanceMeters != null)
                      distanceLabel(stay.distanceMeters!),
                  ].where((s) => s.isNotEmpty).join(' · '),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  '${stay.maxGuests} guests · ${stay.bedrooms} bedroom${stay.bedrooms == 1 ? '' : 's'} · ${stay.beds} bed${stay.beds == 1 ? '' : 's'}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      inr(stay.pricePerNightMinor),
                      style: const TextStyle(
                        color: AppColors.fg,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const Text(
                      ' / night',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
                if (stay.coupleFriendly || stay.instantBook) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (stay.coupleFriendly)
                        const MelaPill(
                          label: 'Couple-friendly',
                          tone: PillTone.rose,
                        ),
                      if (stay.instantBook)
                        const MelaPill(
                          label: 'Instant book',
                          icon: Icons.bolt_rounded,
                          tone: PillTone.gold,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
