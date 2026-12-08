import 'package:flutter/material.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/heat_banner.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trips_page.dart';

import '../../domain/entities/my_bookings.dart';
import '../../domain/utils/booking_entries.dart';
import 'booking_tile.dart';
import 'spa_booking_tile.dart';

/// What is ahead with the next one large, the way to My trips, then what is
/// over. Slivers, for the page's scroll view.
class BookingsList extends StatelessWidget {
  const BookingsList({
    super.key,
    required this.spa,
    required this.tickets,
    this.busyId,
  });

  final List<SpaBookingItem> spa;
  final List<TicketItem> tickets;

  /// The spa booking being cancelled.
  final String? busyId;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.bookings;
    final (:ahead, :past) = splitBookings(spa, tickets);
    return SliverMainAxisGroup(
      slivers: [
        if (ahead.isEmpty && past.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              padding: EdgeInsets.zero,
              title: words.emptyTitle,
              message: words.emptyBody,
              photoAsset: AppAssets.duskPhoto,
            ),
          )
        else if (ahead.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              padding: EdgeInsets.zero,
              icon: Icons.event_available_rounded,
              title: words.noneUpcoming,
            ),
          )
        else ...[
          _title(words.nextUp, first: true),
          SliverToBoxAdapter(
            child: Reveal(child: _tile(context, ahead.first, lead: true)),
          ),
        ],
        if (ahead.length > 1) ...[_title(words.later), _rows(ahead.sublist(1))],
        const SliverToBoxAdapter(child: _StaysBanner()),
        if (past.isNotEmpty) ...[_title(words.past), _rows(past)],
      ],
    );
  }

  static Widget _title(String title, {bool first = false}) =>
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(
            top: first ? 0 : AppSpace.section,
            bottom: AppSpace.lg,
          ),
          child: SectionHeader(title: title),
        ),
      );

  Widget _rows(List<BookingEntry> entries) => SliverList.separated(
    itemCount: entries.length,
    separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
    itemBuilder: (context, i) =>
        Reveal(order: i.clamp(0, 3), child: _tile(context, entries[i])),
  );

  Widget _tile(BuildContext context, BookingEntry entry, {bool lead = false}) {
    final words = context.l10n.bookings;
    switch (entry) {
      case SpaEntry(item: final b):
        return SpaBookingTile(
          booking: b,
          busy: busyId == b.id,
          lead: lead,
          ahead: entry.isAhead,
        );
      case TicketEntry(item: final t):
        return BookingTile(
          key: Key('ticket_${t.id}'),
          lead: lead,
          icon: Icons.confirmation_number_outlined,
          photo: t.photo,
          title: t.eventTitle,
          place: t.venue,
          at: t.startAt,
          ahead: entry.isAhead,
          meta:
              '${words.status(t.status)} · '
              '${words.ticketCount(t.quantity)} · '
              '${words.ticketCode(t.code)}',
        );
    }
  }
}

/// The way to My trips.
class _StaysBanner extends StatelessWidget {
  const _StaysBanner();

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.bookings;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.section),
      child: HeatBanner(
        tapKey: const Key('bookings_trips'),
        icon: Icons.luggage_rounded,
        title: words.stays,
        body: words.openMyTrips,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const TripsPage())),
      ),
    );
  }
}
