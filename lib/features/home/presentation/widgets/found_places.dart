import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/presentation/utils/open_place.dart';
import 'package:rasa/features/saved/presentation/widgets/place_row.dart';

/// Spas, events and stays as a wall of photos: one wide, then two side by
/// side, and again. Each is keyed `<keyPrefix>_<kind>_<id>`.
class FoundPlaces extends StatelessWidget {
  const FoundPlaces({
    super.key,
    required this.places,
    required this.keyPrefix,
    this.title,
  });

  final List<SavedPlace> places;
  final String keyPrefix;

  /// Large, above the photos.
  final String? title;

  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final head = title == null ? 0 : 1;
    // Room for larger text on the photos.
    final height = 110 + MediaQuery.textScalerOf(context).scale(60);
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.xxl + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: head + (places.length / 3).ceil(),
      itemBuilder: (context, i) {
        if (title != null && i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.lg),
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          );
        }
        final group = places.skip((i - head) * 3).take(3).toList();
        return Reveal(
          order: i,
          child: Column(
            children: [
              _line(context, group.take(1), height),
              if (group.length > 1) _line(context, group.skip(1), height),
            ],
          ),
        );
      },
    );
  }

  Widget _line(
    BuildContext context,
    Iterable<SavedPlace> places,
    double height,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: _gap),
    child: SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          for (final p in places)
            Expanded(
              child: PhotoCard(
                key: Key('${keyPrefix}_${p.kind.name}_${p.id}'),
                url: p.photo,
                title: p.title,
                caption: p.place.isEmpty ? null : p.place,
                placeholderIcon: placeIcon(p.kind),
                topLeft: PhotoTag(
                  label: placeKindName(p.kind, context.l10n.saved),
                  icon: placeIcon(p.kind),
                ),
                onTap: () => openPlace(context, p.kind, p.id),
              ),
            ),
        ],
      ),
    ),
  );
}
