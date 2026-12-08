import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/presentation/widgets/save_button.dart';

import '../../domain/entities/stay_entities.dart';
import 'stay_format.dart';
import 'stay_words.dart';

/// What the heart on [stay] saves.
SavedPlace savedStay(StayCard stay) => SavedPlace(
  kind: PlaceKind.stay,
  id: stay.id,
  title: stay.title,
  place: stay.place,
  photo: stay.photos.isEmpty ? '' : stay.photos.first,
);

/// A home in a list: its photo, with the title, the place and the price a
/// night on it. As wide as its parent.
class StayCardTile extends StatelessWidget {
  const StayCardTile({super.key, required this.stay, required this.onTap});
  final StayCard stay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth > 300;
        return SizedBox(
          height: wide ? 270 : 230,
          child: PhotoCard(
            key: Key('stayCard_${stay.id}'),
            large: wide,
            url: stay.photos.isEmpty ? null : stay.photos.first,
            title: stay.title,
            caption: [
              stay.place,
              if (stay.distanceMeters != null)
                words.distanceAway(stay.distanceMeters!),
            ].where((s) => s.isNotEmpty).join(' · '),
            placeholderIcon: Icons.cottage_outlined,
            topLeft: stay.ratingCount > 0
                ? PhotoTag(
                    label: stay.ratingAvg.toStringAsFixed(1),
                    icon: Icons.star_rounded,
                  )
                : null,
            topRight: SaveButton(place: savedStay(stay)),
            onTap: onTap,
            footer: Row(
              children: [
                Flexible(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        text: inr(stay.pricePerNightMinor),
                        style: text.titleMedium?.copyWith(
                          color: tones.art.champagne,
                          fontWeight: FontWeight.w700,
                        ),
                        children: [
                          TextSpan(
                            text: ' ${words.perNight}',
                            style: text.bodySmall?.copyWith(
                              color: tones.onPhoto,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  flex: 4,
                  child: Text(
                    [
                      words.kind(stay.kind),
                      if (stay.coupleFriendly) words.coupleFriendly,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: text.labelMedium?.copyWith(color: tones.onPhoto),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// "★ 4.8".
class StayRating extends StatelessWidget {
  const StayRating(this.average, {super.key});

  final double average;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.star_rounded, size: 18, color: AppTones.of(context).rating),
      const SizedBox(width: 2),
      Text(
        average.toStringAsFixed(1),
        style: Theme.of(context).textTheme.titleSmall,
      ),
    ],
  );
}
