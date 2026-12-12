import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../browse/pages/stays_page.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/trips_bloc.dart';
import '../widgets/trip_tiles.dart';
import 'trip_detail_page.dart';

/// My stays: upcoming first, then past.
class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // The website leaves this to the phone app.
    if (context.inBrowser) return const AppOnlyPage(feature: AppOnly.stays);
    return BlocProvider(
      create: (_) => sl<TripsBloc>()..add(const TripsOpened()),
      child: Scaffold(
        body: Column(
          children: [
            PageHeader(
              title: context.l10n.stays.myTrips,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: BlocBuilder<TripsBloc, TripsState>(
                builder: (context, state) => _body(context, state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, TripsState s) {
    final words = context.l10n.stays;
    final bloc = context.read<TripsBloc>();
    switch (s.status) {
      case TripsStatus.initial:
      case TripsStatus.loading:
        return AppSkeleton(
          child: _TripList(
            upcoming: const [_placeholder],
            past: const [_placeholder, _placeholder],
            onOpen: (_) {},
          ),
        );
      case TripsStatus.failure:
        return ReloadWidget(
          errorMessage: staysFailureMessage(
            context.l10n,
            s.failure,
            fallback: words.loadTripsFailed,
          ),
          onReload: () => bloc.add(const TripsOpened()),
        );
      case TripsStatus.ready:
        if (s.trips.isEmpty) {
          return SingleChildScrollView(
            child: EmptyState(
              padding: const EdgeInsets.all(AppSpace.page),
              photoAsset: AppAssets.staysPhoto,
              title: words.noTrips,
              message: words.noTripsHint,
              actionLabel: words.findStay,
              actionKey: const Key('trips_findStay'),
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const StaysPage()),
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => bloc.add(const TripsOpened()),
          child: _TripList(
            upcoming: s.upcoming,
            past: s.past,
            onOpen: (trip) async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      TripDetailPage(tripId: trip.id, initial: trip),
                ),
              );
              bloc.add(const TripsOpened());
            },
          ),
        );
    }
  }
}

/// Fills the skeleton while trips load; its words are never readable.
const _placeholder = Trip(
  id: '',
  code: '',
  status: TripStatus.confirmed,
  checkIn: '2030-01-10',
  checkOut: '2030-01-12',
  stayTitle: 'A quiet home',
  stayPlace: 'The area, your city',
  price: StayPrice(nightlyMinor: 0, nights: 2, subtotalMinor: 0, totalMinor: 0),
);

class _TripList extends StatelessWidget {
  const _TripList({
    required this.upcoming,
    required this.past,
    required this.onOpen,
  });

  final List<Trip> upcoming;
  final List<Trip> past;
  final ValueChanged<Trip> onOpen;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.section,
      ),
      children: [
        if (upcoming.isNotEmpty) ...[
          SectionHeader(title: words.upcoming),
          const SizedBox(height: AppSpace.md),
          Reveal(
            child: NextTripTile(
              trip: upcoming.first,
              onTap: () => onOpen(upcoming.first),
            ),
          ),
          for (final (i, t) in upcoming.skip(1).indexed) ...[
            const SizedBox(height: AppSpace.md),
            Reveal(
              order: i + 1,
              child: TripRow(trip: t, onTap: () => onOpen(t)),
            ),
          ],
          const SizedBox(height: AppSpace.section),
        ],
        if (past.isNotEmpty) ...[
          SectionHeader(title: words.pastAndCancelled),
          for (final (i, t) in past.indexed) ...[
            const SizedBox(height: AppSpace.md),
            Reveal(
              order: i < 4 ? i + 2 : 0,
              child: TripRow(trip: t, past: true, onTap: () => onOpen(t)),
            ),
          ],
        ],
      ],
    );
  }
}
