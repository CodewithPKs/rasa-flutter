import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/widgets/heat_banner.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../detail/pages/stay_detail_page.dart';
import '../../host/pages/host_home_page.dart';
import '../../trips/pages/trips_page.dart';
import '../../widgets/stay_card.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/stays_browse_bloc.dart';
import '../widgets/stays_search.dart';

/// Homes to stay in, nearest first, from verified hosts.
///
/// Set [embedded] to true inside the Explore tab, which has its own header
/// and place.
class StaysPage extends StatelessWidget {
  const StaysPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final loc = context.read<LocationBloc>().state;
    return BlocProvider(
      create: (_) => sl<StaysBrowseBloc>()
        ..add(
          StaysBrowseOpened(
            lat: loc.location?.lat,
            lng: loc.location?.lng,
            city: loc.location?.city,
          ),
        ),
      child: BlocListener<LocationBloc, LocationState>(
        listenWhen: (a, b) => a.location != b.location,
        listener: (context, loc) => context.read<StaysBrowseBloc>().add(
          StaysBrowseOpened(
            lat: loc.location?.lat,
            lng: loc.location?.lng,
            city: loc.location?.city,
          ),
        ),
        child: embedded ? const _StaysList(embedded: true) : const _FullPage(),
      ),
    );
  }
}

class _FullPage extends StatelessWidget {
  const _FullPage();

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: words.pageTitle,
            onBack: () => Navigator.of(context).maybePop(),
            trailing: TextButton.icon(
              key: const Key('stays_myTrips'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const TripsPage()),
              ),
              icon: const Icon(Icons.luggage_rounded, size: 18),
              label: Text(words.myTrips),
            ),
          ),
          const Expanded(child: _StaysList(embedded: false)),
        ],
      ),
    );
  }
}

class _StaysList extends StatelessWidget {
  const _StaysList({required this.embedded});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return BlocBuilder<StaysBrowseBloc, StaysBrowseState>(
      builder: (context, state) => RefreshIndicator(
        onRefresh: () async =>
            context.read<StaysBrowseBloc>().add(const StaysRefreshed()),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            top: embedded ? AppSpace.md : 0,
            bottom: embedded ? AppSpace.tabBottom : AppSpace.section,
          ),
          children: [
            if (!embedded)
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpace.page,
                  0,
                  AppSpace.page,
                  AppSpace.md,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: LocationChip(),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
              child: StaysSearchBlock(search: state.search),
            ),
            const SizedBox(height: AppSpace.md),
            StaysFilters(search: state.search),
            const SizedBox(height: AppSpace.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ..._results(context, state),
                  HeatBanner(
                    key: const Key('stays_hostCta'),
                    icon: Icons.key_rounded,
                    title: words.hostYourHome,
                    body: words.hostCtaBody,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const HostHomePage(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context, StaysBrowseState state) {
    final words = context.l10n.stays;
    Widget tile(StayCard stay, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: StayCardTile(stay: stay, onTap: onTap),
    );
    switch (state.status) {
      case StaysBrowseStatus.initial:
      case StaysBrowseStatus.loading:
        return [
          AppSkeleton(
            child: Column(
              children: [for (final s in _placeholders) tile(s, () {})],
            ),
          ),
        ];
      case StaysBrowseStatus.failure:
        return [
          ReloadWidget(
            errorMessage: staysFailureMessage(
              context.l10n,
              state.failure,
              fallback: words.loadStaysFailed,
            ),
            onReload: () =>
                context.read<StaysBrowseBloc>().add(const StaysRefreshed()),
          ),
          const SizedBox(height: AppSpace.xl),
        ];
      case StaysBrowseStatus.ready:
        if (state.stays.isEmpty) {
          return [
            EmptyState(
              key: const Key('stays_empty'),
              padding: const EdgeInsets.only(bottom: AppSpace.xxl),
              photoAsset: AppAssets.staysPhoto,
              title: state.search.checkIn == null
                  ? words.emptyNearby
                  : words.emptyForDates,
              message: words.emptyHint,
            ),
          ];
        }
        return [
          for (final (i, stay) in state.stays.indexed)
            Reveal(
              key: ValueKey('reveal_${stay.id}'),
              order: i + 1,
              child: tile(
                stay,
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StayDetailPage(
                      stayId: stay.id,
                      checkIn: state.search.checkIn,
                      checkOut: state.search.checkOut,
                      guests: state.search.guests,
                    ),
                  ),
                ),
              ),
            ),
        ];
    }
  }
}

/// Fill the skeleton while homes load; their words are never readable.
const _placeholders = [
  StayCard(
    id: '',
    title: 'A quiet home',
    area: 'The area',
    city: 'Your city',
    pricePerNightMinor: 150000,
  ),
  StayCard(
    id: '',
    title: 'A sunny room',
    area: 'The area',
    city: 'Your city',
    pricePerNightMinor: 150000,
  ),
];
