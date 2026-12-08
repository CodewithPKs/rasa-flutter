import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/photo_card.dart';

import '../../domain/entities/saved_place.dart';
import '../utils/open_place.dart';
import 'place_row.dart';
import 'save_button.dart';

/// A spa, event or stay as a photo with its name, its kind and the heart.
class PlacePhoto extends StatelessWidget {
  const PlacePhoto({super.key, required this.place, this.large = false});

  final SavedPlace place;
  final bool large;

  @override
  Widget build(BuildContext context) => PhotoCard(
    large: large,
    url: place.photo,
    title: place.title,
    caption: [
      placeKindName(place.kind, context.l10n.saved),
      place.place,
    ].where((s) => s.isNotEmpty).join(' · '),
    placeholderIcon: placeIcon(place.kind),
    topLeft: FireTile(icon: placeIcon(place.kind), size: 34),
    topRight: SaveButton(place: place),
    onTap: () => openPlace(context, place.kind, place.id),
  );
}

/// The saved places pinned up like a mood board: the newest wide, the rest in
/// two columns of which the right one hangs lower.
class SavedBoard extends StatelessWidget {
  const SavedBoard({super.key, required this.places});

  final List<SavedPlace> places;

  Widget _photo(int i, {bool large = false}) => Reveal(
    key: Key('saved_${places[i].kind.name}_${places[i].id}'),
    order: i.clamp(0, 6),
    child: AspectRatio(
      aspectRatio: large
          ? 1.35
          // Tall and short by turns, so the two columns don't line up.
          : (i % 4 == 1 || i % 4 == 0)
          ? 0.74
          : 0.94,
      child: PlacePhoto(place: places[i], large: large),
    ),
  );

  Widget _column(int from) => Expanded(
    child: Column(
      spacing: AppSpace.md,
      children: [for (var i = from; i < places.length; i += 2) _photo(i)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (places.isEmpty) return const SizedBox.shrink();
    return Column(
      spacing: AppSpace.md,
      children: [
        _photo(0, large: true),
        if (places.length == 2)
          _photo(1, large: true)
        else if (places.length > 2)
          Row(
            spacing: AppSpace.md,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [_column(1), _column(2)],
          ),
      ],
    );
  }
}
