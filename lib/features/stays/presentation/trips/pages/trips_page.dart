import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/stay_words.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/trips_bloc.dart';
import 'trip_detail_page.dart';

/// My stays: upcoming first, then past.
class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return BlocProvider(
      create: (_) => sl<TripsBloc>()..add(const TripsOpened()),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: Text(
            words.myTrips,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: MelaBackground(
          child: BlocBuilder<TripsBloc, TripsState>(
            builder: (context, s) {
              final bloc = context.read<TripsBloc>();
              if (s.status == TripsStatus.loading ||
                  s.status == TripsStatus.initial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                );
              }
              if (s.status == TripsStatus.failure) {
                return ReloadWidget(
                  errorMessage: staysFailureMessage(
                    context.l10n,
                    s.failure,
                    fallback: words.loadTripsFailed,
                  ),
                  onReload: () => bloc.add(const TripsOpened()),
                );
              }
              if (s.trips.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      words.noTrips,
                      textAlign: TextAlign.center,
                      style: MelaText.muted(context),
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                color: AppColors.accent,
                onRefresh: () async => bloc.add(const TripsOpened()),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                  children: [
                    if (s.upcoming.isNotEmpty) ...[
                      Text(
                        words.upcoming.toUpperCase(),
                        style: MelaText.muted(context, size: 12),
                      ),
                      const SizedBox(height: 8),
                      for (final t in s.upcoming) _TripRow(trip: t),
                      const SizedBox(height: 12),
                    ],
                    if (s.past.isNotEmpty) ...[
                      Text(
                        words.pastAndCancelled.toUpperCase(),
                        style: MelaText.muted(context, size: 12),
                      ),
                      const SizedBox(height: 8),
                      for (final t in s.past) _TripRow(trip: t),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TripRow extends StatelessWidget {
  const _TripRow({required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final bloc = context.read<TripsBloc>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MelaCard(
        key: Key('trip_${trip.id}'),
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TripDetailPage(tripId: trip.id, initial: trip),
            ),
          );
          bloc.add(const TripsOpened());
        },
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 72,
                height: 72,
                child: ArtImage(
                  url: trip.stayPhoto.isEmpty ? null : trip.stayPhoto,
                  seed: trip.stayTitle.length,
                  icon: Icons.house_rounded,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trip.stayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    words.stayRange(trip.checkIn, trip.checkOut),
                    style: MelaText.muted(context, size: 12),
                  ),
                  const SizedBox(height: 4),
                  // Shrinks to fit, so a long status never overflows.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MelaPill(
                      label: words.tripStatus(trip.status),
                      tone: trip.status.upcoming
                          ? PillTone.leaf
                          : PillTone.glass,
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
}
