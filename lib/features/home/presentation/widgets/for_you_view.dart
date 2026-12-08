import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/heat_ribbon.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/features/dost/presentation/widgets/dost_home_card.dart';
import 'package:rasa/features/events/domain/entities/event_entities.dart';
import 'package:rasa/features/events/presentation/bloc/events_list_bloc.dart';
import 'package:rasa/features/events/presentation/pages/organise_page.dart';
import 'package:rasa/features/events/presentation/utils/events_failure_message.dart';
import 'package:rasa/features/events/presentation/widgets/event_mini_card.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';
import 'package:rasa/features/profile/presentation/bloc/my_profile_bloc.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';
import 'package:rasa/features/saved/presentation/utils/open_place.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';
import 'package:rasa/features/spa/presentation/utils/spa_failure_message.dart';
import 'package:rasa/features/spa/presentation/widgets/spa_card.dart';
import 'package:rasa/features/stays/domain/entities/stay_entities.dart';
import 'package:rasa/features/stays/presentation/browse/bloc/stays_browse_bloc.dart';
import 'package:rasa/features/stays/presentation/widgets/stay_card.dart';
import 'package:rasa/features/stays/presentation/widgets/stays_failure_message.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'explore_sections.dart';
import 'home_blocks.dart';
import 'home_deck.dart';

/// The first page of the app: a deck of posters, then a little of everything
/// that is really on in the user's city.
class ForYouView extends StatelessWidget {
  const ForYouView({
    super.key,
    required this.onShow,
    required this.onOpenDiscover,
    required this.onCompleteProfile,
  });

  final ValueChanged<ExploreSection> onShow;
  final VoidCallback onOpenDiscover;
  final VoidCallback onCompleteProfile;

  void _reloadSpas(BuildContext context) {
    final l = context.read<LocationBloc>().state;
    context.read<SpaListBloc>().add(
      SpaListRequested(l.city, lng: l.location?.lng, lat: l.location?.lat),
    );
  }

  void _reloadEvents(BuildContext context) {
    final l = context.read<LocationBloc>().state;
    context.read<EventsListBloc>().add(
      EventsRequested(l.city, lng: l.location?.lng, lat: l.location?.lat),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    _reloadSpas(context);
    _reloadEvents(context);
    context.read<StaysBrowseBloc>().add(const StaysRefreshed());
    context.read<MyProfileBloc>().add(const MyProfileRequested());
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.home;
    final city = context.select((LocationBloc b) => b.state.city);
    final name = context.select(
      (MyProfileBloc b) => b.state.profile.name.trim().split(' ').first,
    );
    final nothingHere =
        context.select(
          (SpaListBloc b) =>
              b.state.status == SpaListStatus.success && b.state.spas.isEmpty,
        ) &&
        context.select(
          (EventsListBloc b) =>
              b.state.status == EventsListStatus.ready &&
              b.state.events.isEmpty,
        ) &&
        context.select(
          (StaysBrowseBloc b) =>
              b.state.status == StaysBrowseStatus.ready &&
              b.state.stays.isEmpty,
        );

    Widget inset(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
      child: child,
    );

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        key: const Key('home_forYou'),
        padding: const EdgeInsets.only(
          top: AppSpace.sm,
          bottom: AppSpace.tabBottom,
        ),
        children: [
          Reveal(
            child: inset(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    words.greeting(name, DateTime.now().hour),
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  Text(
                    words.planIn(city),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Reveal(
            order: 1,
            child: HomeDeck(city: city, onMeet: onOpenDiscover, onShow: onShow),
          ),
          const SizedBox(height: AppSpace.lg),
          HeatRibbon(text: context.l10n.auth.tagline),
          Reveal(
            order: 2,
            child: inset(ProfileNudge(onTap: onCompleteProfile)),
          ),
          const SizedBox(height: AppSpace.section),
          if (nothingHere)
            EmptyState(
              title: words.arrivingIn(city),
              message: words.arrivingBody,
              photoAsset: AppAssets.spaPhoto,
              actionLabel: words.changeCity,
              actionKey: const Key('home_changeCity'),
              onAction: () => showLocationSheet(context),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
            )
          else ...[
            inset(
              SectionHeader(
                title: words.spasNearYou,
                actionLabel: words.seeAll,
                onAction: () => onShow(ExploreSection.spas),
                actionKey: const Key('home_allSpas'),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            _Spas(city: city, onRetry: () => _reloadSpas(context)),
            const SizedBox(height: AppSpace.section),
            inset(
              SectionHeader(
                title: words.partiesNearYou,
                actionLabel: words.seeAll,
                onAction: () => onShow(ExploreSection.events),
                actionKey: const Key('home_allEvents'),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            inset(_Events(city: city, onRetry: () => _reloadEvents(context))),
            const SizedBox(height: AppSpace.section),
            inset(
              SectionHeader(
                title: words.roomsNearYou,
                actionLabel: words.seeAll,
                onAction: () => onShow(ExploreSection.stays),
                actionKey: const Key('home_allStays'),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            _Stays(city: city),
          ],
          const _Recent(),
          const SizedBox(height: AppSpace.section),
          inset(const DostHomeCard()),
          inset(
            HostBanner(
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const OrganisePage())),
            ),
          ),
        ],
      ),
    );
  }
}

const _loadingSpa = Spa(
  id: '',
  name: 'A spa near you',
  description: '',
  city: '',
  area: 'Its neighbourhood',
  addressLine: '',
  photos: [],
  homeVisitAvailable: false,
  coupleFriendly: false,
  ratingAvg: 0,
  ratingCount: 0,
  licenceNo: '',
);

const _loadingStay = StayCard(
  id: '',
  title: 'A home near you',
  area: 'Its neighbourhood',
  pricePerNightMinor: 200000,
);

final _loadingEvent = Event(
  id: '',
  title: 'An evening nearby',
  description: '',
  city: '',
  venue: 'The venue',
  lng: 0,
  lat: 0,
  startAt: DateTime(2026, 1, 1, 19),
  priceMinor: 50000,
  capacity: 10,
  ticketsSold: 0,
  photos: const [],
  houseRules: const [],
  minAge: 18,
  maxAge: 60,
  nearbyEnabled: false,
);

class _Spas extends StatelessWidget {
  const _Spas({required this.city, required this.onRetry});
  final String city;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SpaListBloc>().state;
    if (state.status == SpaListStatus.failure) {
      return RailMessage(
        text: _message(
          state.failure,
          context.l10n.spa.listLoadFailed,
          (f) => spaFailureMessage(f, context.l10n),
        ),
        onRetry: onRetry,
      );
    }
    final ready = state.status == SpaListStatus.success;
    if (ready && state.spas.isEmpty) {
      return RailMessage(text: context.l10n.home.noSpasIn(city));
    }
    final spas = ready ? state.spas : const [_loadingSpa, _loadingSpa];
    return Skeletonizer(
      enabled: !ready,
      child: Rail(
        children: [
          for (var i = 0; i < spas.length; i++)
            SizedBox(
              height: 250,
              child: SpaMiniCard(
                spa: spas[i],
                seed: i,
                onTap: ready
                    ? () => openPlace(context, PlaceKind.spa, spas[i].id)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _Events extends StatelessWidget {
  const _Events({required this.city, required this.onRetry});
  final String city;
  final VoidCallback onRetry;

  /// Enough to show what is on; the rest is one tap away.
  static const _shown = 3;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EventsListBloc>().state;
    if (state.status == EventsListStatus.failure) {
      return RailMessage(
        inset: false,
        text: _message(
          state.failure,
          context.l10n.events.listLoadFailed,
          (f) => eventsFailureMessage(f, context.l10n),
        ),
        onRetry: onRetry,
      );
    }
    final ready = state.status == EventsListStatus.ready;
    if (ready && state.events.isEmpty) {
      return RailMessage(
        inset: false,
        text: context.l10n.home.noPartiesIn(city),
      );
    }
    final events = ready
        ? state.events.take(_shown).toList()
        : [_loadingEvent, _loadingEvent];
    return Skeletonizer(
      enabled: !ready,
      child: Column(
        children: [
          for (var i = 0; i < events.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpace.md),
            EventMiniCard(
              event: events[i],
              seed: i,
              onTap: () {
                if (ready) openPlace(context, PlaceKind.event, events[i].id);
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _Stays extends StatelessWidget {
  const _Stays({required this.city});
  final String city;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StaysBrowseBloc>().state;
    if (state.status == StaysBrowseStatus.failure) {
      return RailMessage(
        text: staysFailureMessage(
          context.l10n,
          state.failure,
          fallback: context.l10n.common.somethingBroke,
        ),
        onRetry: () =>
            context.read<StaysBrowseBloc>().add(const StaysRefreshed()),
      );
    }
    final ready = state.status == StaysBrowseStatus.ready;
    if (ready && state.stays.isEmpty) {
      return RailMessage(text: context.l10n.home.noStaysIn(city));
    }
    final stays = ready
        ? state.stays.take(8).toList()
        : const [_loadingStay, _loadingStay];
    return Skeletonizer(
      enabled: !ready,
      child: Rail(
        children: [
          for (final stay in stays)
            SizedBox(
              width: 250,
              child: StayCardTile(
                stay: stay,
                onTap: () {
                  if (ready) openPlace(context, PlaceKind.stay, stay.id);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Recent extends StatelessWidget {
  const _Recent();

  @override
  Widget build(BuildContext context) {
    final places = context.watch<SavedBloc?>()?.state.shelf.recent ?? const [];
    if (places.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpace.section),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
          child: SectionHeader(title: context.l10n.saved.recent),
        ),
        const SizedBox(height: AppSpace.md),
        Rail(
          key: const Key('home_recent'),
          children: [for (final place in places) RecentPlace(place: place)],
        ),
      ],
    );
  }
}

String _message(
  Failure? failure,
  String fallback,
  String Function(Failure) toWords,
) => failure == null ? fallback : toWords(failure);
