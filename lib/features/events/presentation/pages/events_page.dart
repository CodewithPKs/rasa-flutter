import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/art/page_aura.dart';
import 'package:rasa/core/widgets/chips/filter_chip_button.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/heat_banner.dart';
import 'package:rasa/core/widgets/heat_ribbon.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';

import '../../domain/entities/event_entities.dart';
import '../bloc/events_list_bloc.dart';
import '../utils/events_failure_message.dart';
import '../widgets/event_format.dart';
import '../widgets/event_mini_card.dart';
import '../widgets/event_poster.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'event_detail_page.dart';
import 'organise_page.dart';

/// Events for the user's city by default (nearest first), any live city or
/// all of them on a chip tap. Follows the app-wide location.
///
/// Set [showHeader] to false inside the Explore tab, which has its own header.
class EventsPage extends StatelessWidget {
  const EventsPage({super.key, this.showHeader = true});

  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final loc = context.read<LocationBloc>().state;
    return BlocProvider(
      create: (_) => sl<EventsListBloc>()
        ..add(
          EventsRequested(
            loc.city,
            lng: loc.location?.lng,
            lat: loc.location?.lat,
          ),
        ),
      child: BlocListener<LocationBloc, LocationState>(
        listenWhen: (a, b) => a.location != b.location && b.location != null,
        listener: (context, l) => context.read<EventsListBloc>().add(
          EventsCityFilterChanged(
            l.city,
            lng: l.location?.lng,
            lat: l.location?.lat,
          ),
        ),
        child: _EventsView(showHeader: showHeader),
      ),
    );
  }
}

/// A chip tap: your own city uses your exact spot, another city its centre.
EventsCityFilterChanged _filterFor(BuildContext context, String filter) {
  final mine = context.read<LocationBloc>().state.location;
  if (mine != null && mine.city == filter) {
    return EventsCityFilterChanged(filter, lng: mine.lng, lat: mine.lat);
  }
  final c = cityNamed(filter);
  return EventsCityFilterChanged(filter, lng: c?.lng, lat: c?.lat);
}

void _organise(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const OrganisePage()));

void _open(BuildContext context, Event event) => Navigator.of(context).push(
  MaterialPageRoute<void>(builder: (_) => EventDetailPage(eventId: event.id)),
);

const _page = EdgeInsets.symmetric(horizontal: AppSpace.page);

class _EventsView extends StatelessWidget {
  const _EventsView({required this.showHeader});

  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final theme = Theme.of(context);
    return BlocBuilder<EventsListBloc, EventsListState>(
      builder: (context, state) => CustomScrollView(
        slivers: [
          if (showHeader)
            SliverToBoxAdapter(
              child: PageAura(
                child: Padding(
                  padding: _page.copyWith(top: AppSpace.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          words.title,
                          style: theme.textTheme.displayLarge,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        words.intro,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SliverPadding(
            padding: _page.copyWith(top: AppSpace.md, bottom: AppSpace.lg),
            sliver: SliverToBoxAdapter(child: _CityChips(state: state)),
          ),
          ..._programme(context, state),
          if (state.status != EventsListStatus.ready || state.events.isNotEmpty)
            SliverPadding(
              padding: _page.copyWith(top: AppSpace.page),
              sliver: SliverToBoxAdapter(
                child: HeatBanner(
                  key: const Key('events_host'),
                  title: words.hostYourOwn,
                  body: words.hostForNine,
                  icon: Icons.celebration_rounded,
                  onTap: () => _organise(context),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpace.tabBottom)),
        ],
      ),
    );
  }

  List<Widget> _programme(BuildContext context, EventsListState state) {
    final words = context.l10n.events;
    switch (state.status) {
      case EventsListStatus.initial:
      case EventsListStatus.loading:
        return [
          SliverPadding(
            padding: _page,
            sliver: SliverToBoxAdapter(
              child: AppSkeleton(
                child: Column(
                  spacing: AppSpace.md,
                  children: [
                    EventLeadPoster(event: eventPlaceholder, onTap: () {}),
                    for (var i = 1; i < 4; i++)
                      EventMiniCard(
                        event: eventPlaceholder,
                        seed: i,
                        detailed: true,
                        onTap: () {},
                      ),
                  ],
                ),
              ),
            ),
          ),
        ];
      case EventsListStatus.failure:
        return [
          SliverToBoxAdapter(
            child: ReloadWidget(
              errorMessage: state.failure == null
                  ? words.listLoadFailed
                  : eventsFailureMessage(state.failure!, context.l10n),
              onReload: () => context.read<EventsListBloc>().add(
                _filterFor(context, state.filter),
              ),
            ),
          ),
        ];
      case EventsListStatus.ready:
        if (state.events.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: EmptyState(
                padding: _page.copyWith(top: AppSpace.sm),
                photoAsset: AppAssets.eveningPhoto,
                title: state.filter == allCitiesFilter
                    ? words.noneAnywhere
                    : words.noneIn(state.filter),
                message: words.beFirstToHost,
                actionLabel: words.hostYourOwn,
                actionKey: const Key('events_emptyHost'),
                onAction: () => _organise(context),
              ),
            ),
          ];
        }
        final lead = state.events.first;
        final rest = state.events.skip(1).toList();
        return [
          SliverPadding(
            padding: _page,
            sliver: SliverToBoxAdapter(
              child: Reveal(
                key: ValueKey('lead_${lead.id}'),
                child: EventLeadPoster(
                  key: Key('event_${lead.id}'),
                  event: lead,
                  onTap: () => _open(context, lead),
                ),
              ),
            ),
          ),
          if (rest.isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
              sliver: SliverToBoxAdapter(
                child: HeatRibbon(text: words.ribbon, height: 38),
              ),
            ),
            SliverPadding(
              padding: _page,
              sliver: SliverList.separated(
                itemCount: rest.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
                itemBuilder: (context, i) => Reveal(
                  // Further down they arrive as they are scrolled to.
                  order: i < 3 ? i + 2 : 0,
                  child: EventMiniCard(
                    key: Key('event_${rest[i].id}'),
                    event: rest[i],
                    seed: i + 1,
                    detailed: true,
                    onTap: () => _open(context, rest[i]),
                  ),
                ),
              ),
            ),
          ],
        ];
    }
  }
}

class _CityChips extends StatelessWidget {
  const _CityChips({required this.state});

  final EventsListState state;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final c in <String>{
          allCitiesFilter,
          context.select((LocationBloc b) => b.state.city),
          state.filter,
        })
          FilterChipButton(
            label: c == allCitiesFilter ? words.allCities : c,
            showDropdownArrow: false,
            fillWhenSelected: true,
            selected: state.filter == c,
            onPressed: () =>
                context.read<EventsListBloc>().add(_filterFor(context, c)),
          ),
      ],
    );
  }
}
