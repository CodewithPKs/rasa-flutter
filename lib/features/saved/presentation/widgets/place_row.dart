import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/saved_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/app_network_image.dart';

import '../../domain/entities/saved_place.dart';
import '../utils/open_place.dart';

IconData placeIcon(PlaceKind kind) => switch (kind) {
  PlaceKind.spa => Icons.spa_outlined,
  PlaceKind.event => Icons.confirmation_number_outlined,
  PlaceKind.stay => Icons.bed_outlined,
};

/// 'Spa', 'Event' or 'Stay'.
String placeKindName(PlaceKind kind, SavedStrings words) => switch (kind) {
  PlaceKind.spa => words.spa,
  PlaceKind.event => words.event,
  PlaceKind.stay => words.stay,
};

/// A spa, event or stay as one row: its photo running into a card with its
/// name, what and where it is. Tapping it opens its page.
class PlaceRow extends StatelessWidget {
  const PlaceRow({super.key, required this.place, this.trailing});

  final SavedPlace place;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.page,
        vertical: 6,
      ),
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: () => openPlace(context, place.kind, place.id),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 92),
                child: SizedBox(
                  width: 104,
                  child: AppNetworkImage(
                    url: place.photo,
                    placeholderIcon: placeIcon(place.kind),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 19,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        [
                          placeKindName(place.kind, context.l10n.saved),
                          place.place,
                        ].where((s) => s.isNotEmpty).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpace.sm),
                  child: Center(child: trailing),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
