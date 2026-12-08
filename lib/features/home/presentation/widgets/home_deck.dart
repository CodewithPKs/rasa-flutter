import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_art.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';
import 'package:rasa/core/widgets/poster_deck.dart';
import 'package:rasa/features/events/presentation/bloc/events_list_bloc.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';
import 'package:rasa/features/stays/presentation/browse/bloc/stays_browse_bloc.dart';

import 'explore_sections.dart';

/// The posters that open Explore: the kiss that leads to Discover, then a
/// night out, a night in and a spa. They show a photo from the city when it
/// has one and Rasa's own otherwise, so the page is never bare.
class HomeDeck extends StatelessWidget {
  const HomeDeck({
    super.key,
    required this.city,
    required this.onMeet,
    required this.onShow,
  });

  final String city;
  final VoidCallback onMeet;
  final ValueChanged<ExploreSection> onShow;

  static String? _first(List<String> photos) =>
      photos.isEmpty ? null : photos.first;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.home;
    final event = context.select(
      (EventsListBloc b) =>
          b.state.events.isEmpty ? null : _first(b.state.events.first.photos),
    );
    final stay = context.select(
      (StaysBrowseBloc b) =>
          b.state.stays.isEmpty ? null : _first(b.state.stays.first.photos),
    );
    final spa = context.select(
      (SpaListBloc b) =>
          b.state.spas.isEmpty ? null : _first(b.state.spas.first.photos),
    );
    final posters = [
      (
        ExploreSection.events,
        event,
        AppAssets.eveningPhoto,
        words.posterEvents,
        words.eventsIn(city),
      ),
      (
        ExploreSection.stays,
        stay,
        AppAssets.duskPhoto,
        words.posterStays,
        words.staysIn(city),
      ),
      (
        ExploreSection.spas,
        spa,
        AppAssets.spaPhoto,
        words.posterSpas,
        words.spasIn(city),
      ),
    ];
    return PosterDeck(
      count: posters.length + 1,
      height: 372,
      builder: (context, i, turn) {
        if (i == 0) return MeetStory(city: city, onTap: onMeet);
        final (section, photo, asset, title, caption) = posters[i - 1];
        return PhotoCard(
          tapKey: Key('home_poster_${section.name}'),
          large: true,
          url: photo,
          asset: asset,
          shift: turn,
          title: title,
          caption: caption,
          onTap: () => onShow(section),
        );
      },
    );
  }
}

/// The kiss that opens Explore, and the way into Discover.
class MeetStory extends StatelessWidget {
  const MeetStory({super.key, required this.city, required this.onTap});

  final String city;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.home;
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final ink = tones.onPhoto;
    return PressScale(
      child: Semantics(
        button: true,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: tones.art.pink.withValues(alpha: 0.4)),
          ),
          child: ClipRRect(
            borderRadius: AppRadius.lgAll,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const HeatArt(focus: Alignment(0.02, -0.4), zoom: 0.62),
                const PhotoScrim(strength: 0.7),
                Positioned(
                  left: AppSpace.page,
                  right: AppSpace.page,
                  bottom: AppSpace.page,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Two lines, smaller rather than broken on a small phone.
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.bottomLeft,
                              child: Text(
                                words.meetTitle,
                                style: text.headlineMedium?.copyWith(
                                  color: ink,
                                  height: 1.12,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              words.newPeopleIn(city),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(color: ink),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: tones.art.fire,
                          boxShadow: tones.glow,
                        ),
                        child: Icon(Icons.favorite_rounded, color: ink),
                      ),
                    ],
                  ),
                ),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: const Key('home_meetStory'),
                    onTap: onTap,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
