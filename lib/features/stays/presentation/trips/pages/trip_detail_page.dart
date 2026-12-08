import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/features/safety/presentation/safety_center/pages/safety_center_page.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/trips_bloc.dart';
import '../widgets/trip_reviews.dart';
import '../widgets/trip_sections.dart';
import '../widgets/trip_ticket.dart';

/// One trip: status, the check-in code, the address once confirmed, the
/// host's number, directions, cancellation — and SOS one tap away.
class TripDetailPage extends StatelessWidget {
  const TripDetailPage({super.key, required this.tripId, this.initial});
  final String tripId;
  final Trip? initial;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TripsBloc>()..add(TripOpened(tripId, initial: initial)),
      child: _TripView(tripId: tripId),
    );
  }
}

class _TripView extends StatelessWidget {
  const _TripView({required this.tripId});

  final String tripId;

  /// The snackbar line for [s.notice].
  String _noticeText(BuildContext context, TripsState s) {
    final words = context.l10n.stays;
    final refund = s.trip?.refundMinor ?? 0;
    return switch (s.notice!) {
      TripsNotice.dialerFailed => words.dialerFailed,
      TripsNotice.mapsFailed => words.mapsFailed,
      TripsNotice.cancelFailed => staysFailureMessage(
        context.l10n,
        s.noticeFailure,
        fallback: context.l10n.common.somethingBroke,
      ),
      TripsNotice.cancelled =>
        refund > 0
            ? words.cancelledWithRefund(inr(refund))
            : words.cancelledNoRefund,
    };
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final error = Theme.of(context).colorScheme.error;
    return BlocListener<TripsBloc, TripsState>(
      listenWhen: (a, b) => a.tick != b.tick && b.notice != null,
      listener: (context, s) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_noticeText(context, s)))),
      child: Scaffold(
        body: Column(
          children: [
            PageHeader(
              title: words.yourStay,
              onBack: () => Navigator.of(context).maybePop(),
              trailing: IconButton(
                key: const Key('trip_sos'),
                tooltip: words.safetySos,
                style: IconButton.styleFrom(
                  foregroundColor: error,
                  side: BorderSide(color: error),
                ),
                icon: const Icon(Icons.sos_rounded),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SafetyCenterPage(),
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<TripsBloc, TripsState>(
                builder: (context, s) {
                  final trip = s.trip;
                  if (trip != null) return _Content(trip: trip, busy: s.busy);
                  if (s.status == TripsStatus.failure) {
                    return ReloadWidget(
                      errorMessage: staysFailureMessage(
                        context.l10n,
                        s.failure,
                        fallback: words.loadTripFailed,
                      ),
                      onReload: () =>
                          context.read<TripsBloc>().add(TripOpened(tripId)),
                    );
                  }
                  return const AppSkeleton(
                    child: _Content(trip: _placeholder, busy: false),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fills the skeleton while the trip loads; its words are never readable.
const _placeholder = Trip(
  id: '',
  code: 'ST-000000',
  status: TripStatus.checkedIn,
  checkIn: '2030-01-10',
  checkOut: '2030-01-12',
  guests: 2,
  stayTitle: 'A quiet home',
  stayPlace: 'The area, your city',
  price: StayPrice(
    nightlyMinor: 150000,
    nights: 2,
    subtotalMinor: 300000,
    totalMinor: 300000,
  ),
);

class _Content extends StatelessWidget {
  const _Content({required this.trip, required this.busy});

  final Trip trip;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final t = trip;
    const gap = SizedBox(height: AppSpace.lg);
    Widget note(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpace.lg),
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.sm,
        ),
        child: FireFact(icon: icon, title: text),
      ),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.section,
      ),
      children: [
        Reveal(child: TripTicket(trip: t)),
        if (t.status == TripStatus.requested)
          note(Icons.hourglass_top_rounded, words.paidWaitingForHost),
        if (t.cancelReason.isNotEmpty)
          note(Icons.info_outline_rounded, t.cancelReason),
        if (TripArrival.shownFor(t)) ...[
          gap,
          Reveal(order: 1, child: TripArrival(trip: t)),
        ],
        if (t.status == TripStatus.completed) ...[
          const SizedBox(height: AppSpace.section),
          TripReviews(trip: t),
          const SizedBox(height: AppSpace.sm),
        ],
        gap,
        Reveal(order: 2, child: TripPayment(trip: t)),
        if (t.canCancel) ...[
          gap,
          Reveal(
            order: 3,
            child: TripCancellation(trip: t, busy: busy),
          ),
        ],
      ],
    );
  }
}
