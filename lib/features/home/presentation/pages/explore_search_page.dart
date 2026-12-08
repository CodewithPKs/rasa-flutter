import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/art/page_aura.dart';
import 'package:rasa/core/widgets/search/app_search_bar.dart';
import 'package:rasa/features/events/presentation/bloc/events_list_bloc.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';
import 'package:rasa/features/stays/presentation/browse/bloc/stays_browse_bloc.dart';

import '../utils/place_search.dart';
import '../widgets/found_places.dart';

/// Looks through the spas, events and stays Explore already loaded for the
/// city, by name and area. Nothing is asked from the server.
class ExploreSearchPage extends StatefulWidget {
  const ExploreSearchPage({
    super.key,
    required this.city,
    required this.places,
  });

  final String city;
  final List<SavedPlace> places;

  /// Opens the search over what the blocs of Explore hold right now.
  static Future<void> open(BuildContext context) {
    final page = ExploreSearchPage(
      city: context.read<LocationBloc>().state.city,
      places: [
        for (final s in context.read<SpaListBloc>().state.spas)
          SavedPlace(
            kind: PlaceKind.spa,
            id: s.id,
            title: s.name,
            place: s.area,
            photo: s.firstPhoto ?? '',
          ),
        for (final e in context.read<EventsListBloc>().state.events)
          SavedPlace(
            kind: PlaceKind.event,
            id: e.id,
            title: e.title,
            place: e.venue,
            photo: e.firstPhoto ?? '',
          ),
        for (final s in context.read<StaysBrowseBloc>().state.stays)
          SavedPlace(
            kind: PlaceKind.stay,
            id: s.id,
            title: s.title,
            place: s.place,
            photo: s.photos.firstOrNull ?? '',
          ),
      ],
    );
    return Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => page));
  }

  @override
  State<ExploreSearchPage> createState() => _ExploreSearchPageState();
}

class _ExploreSearchPageState extends State<ExploreSearchPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.home;
    final found = searchPlaces(widget.places, _query);
    return Scaffold(
      body: PageAura(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.xs,
                  AppSpace.sm,
                  AppSpace.page,
                  AppSpace.sm,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: context.l10n.common.back,
                      constraints: const BoxConstraints.tightFor(
                        width: 48,
                        height: 48,
                      ),
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: AppSearchBar(
                        key: const Key('exploreSearch_field'),
                        autofocus: true,
                        hintText: words.searchHint,
                        onChanged: (q) => setState(() => _query = q.trim()),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _query.isEmpty
                    ? widget.places.isEmpty
                          ? _nothing(words.searchStart(widget.city), null)
                          : FoundPlaces(
                              key: const ValueKey('start'),
                              title: words.searchStart(widget.city),
                              places: widget.places,
                              keyPrefix: 'start',
                            )
                    : found.isEmpty
                    ? _nothing(
                        words.noResultsTitle(_query),
                        words.noResultsBody,
                      )
                    : FoundPlaces(
                        key: const ValueKey('found'),
                        places: found,
                        keyPrefix: 'found',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _nothing(String title, String? message) => Align(
    alignment: Alignment.topCenter,
    child: SingleChildScrollView(
      child: EmptyState(
        photoAsset: AppAssets.duskPhoto,
        title: title,
        message: message,
      ),
    ),
  );
}
