import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/presentation/rate/widgets/rate_sheet.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trips_page.dart';

import '../../domain/entities/my_bookings.dart';
import '../bloc/my_bookings_bloc.dart';

String _inr(int minor) =>
    '₹${NumberFormat.decimalPattern('en_IN').format((minor / 100).round())}';

/// Spa bookings, event tickets, and a door to stays — one place.
class MyBookingsPage extends StatelessWidget {
  const MyBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MyBookingsBloc>()..add(const MyBookingsOpened()),
      child: DefaultTabController(
        length: 3,
        child: BlocListener<MyBookingsBloc, MyBookingsState>(
          listenWhen: (a, b) => a.tick != b.tick && b.notice.isNotEmpty,
          listener: (context, s) => ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(s.notice))),
          child: Scaffold(
            backgroundColor: AppColors.bg,
            appBar: AppBar(
              backgroundColor: AppColors.surface,
              iconTheme: const IconThemeData(color: AppColors.fg),
              title: const Text(
                'My bookings',
                style: TextStyle(
                  color: AppColors.fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
              bottom: const TabBar(
                indicatorColor: AppColors.accent,
                labelColor: AppColors.accent,
                unselectedLabelColor: AppColors.muted,
                tabs: [
                  Tab(text: 'Spa'),
                  Tab(text: 'Events'),
                  Tab(text: 'Stays'),
                ],
              ),
            ),
            body: MelaBackground(
              child: BlocBuilder<MyBookingsBloc, MyBookingsState>(
                builder: (context, s) {
                  final bloc = context.read<MyBookingsBloc>();
                  if (s.status == MyBookingsStatus.loading ||
                      s.status == MyBookingsStatus.initial) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.accent),
                    );
                  }
                  if (s.status == MyBookingsStatus.failure) {
                    return ReloadWidget(
                      errorMessage: s.failure?.message ?? 'Couldn’t load',
                      onReload: () => bloc.add(const MyBookingsOpened()),
                    );
                  }
                  return TabBarView(
                    children: [
                      _list(
                        context,
                        s.spa.isEmpty,
                        'No spa bookings yet. Self-care era unlocked? 🧖',
                        [
                          for (final b in s.spa)
                            _SpaRow(b: b, busy: s.busyId == b.id),
                        ],
                      ),
                      _list(
                        context,
                        s.tickets.isEmpty,
                        'No tickets yet — find a party in Events 🎉',
                        [for (final t in s.tickets) _TicketRow(t: t)],
                      ),
                      ListView(
                        padding: const EdgeInsets.all(18),
                        children: [
                          MelaCard(
                            key: const Key('bookings_trips'),
                            padding: const EdgeInsets.all(16),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const TripsPage(),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.luggage_rounded,
                                  color: AppColors.accent,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Open My trips',
                                    style: MelaText.h3(context),
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.muted,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    bool empty,
    String emptyText,
    List<Widget> rows,
  ) {
    if (empty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            emptyText,
            textAlign: TextAlign.center,
            style: MelaText.muted(context),
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: () async =>
          context.read<MyBookingsBloc>().add(const MyBookingsOpened()),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        children: rows,
      ),
    );
  }
}

String _statusLabel(String s) => switch (s) {
  'pending_payment' => 'Awaiting payment',
  'confirmed' => 'Confirmed',
  'in_progress' => 'In progress',
  'completed' => 'Completed',
  'cancelled' => 'Cancelled',
  'no_show' => 'Missed',
  'refunded' => 'Refunded',
  'checked_in' => 'Checked in',
  _ => s,
};

class _SpaRow extends StatelessWidget {
  const _SpaRow({required this.b, required this.busy});
  final SpaBookingItem b;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final when = DateFormat('EEE, d MMM · h:mm a').format(b.scheduledAt);
    final free =
        b.freeCancelUntil != null &&
        DateTime.now().isBefore(b.freeCancelUntil!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MelaCard(
        key: Key('spaBooking_${b.id}'),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: ArtImage(
                      url: b.spaPhoto.isEmpty ? null : b.spaPhoto,
                      seed: b.spaName.length,
                      icon: Icons.spa_rounded,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${b.serviceName}${b.atHome ? ' · at home' : ''}',
                        style: const TextStyle(
                          color: AppColors.fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${b.spaName} · $when',
                        style: MelaText.muted(context, size: 12),
                      ),
                      Text(
                        '${_statusLabel(b.status)} · ${_inr(b.totalMinor)}${b.refundMinor > 0 ? ' · refunded ${_inr(b.refundMinor)}' : ''}',
                        style: MelaText.muted(context, size: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (b.canReview || b.reviewed) ...[
              const SizedBox(height: 8),
              if (b.canReview)
                MelaButton(
                  key: Key('spaBooking_rate_${b.id}'),
                  label: 'Rate your visit ⭐',
                  style: MelaButtonStyle.line,
                  height: 40,
                  onPressed: () async {
                    final bloc = context.read<MyBookingsBloc>();
                    final messenger = ScaffoldMessenger.of(context);
                    final saved = await RateSheet.show(
                      context,
                      target: ReviewTarget.spaVisit,
                      id: b.id,
                      title: 'How was ${b.spaName}?',
                      subtitle: '${b.serviceName} · $when',
                    );
                    if (saved == null) return;
                    bloc.add(const MyBookingsOpened());
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Thanks for rating! It helps others pick ⭐',
                        ),
                      ),
                    );
                  },
                )
              else
                const Align(
                  alignment: Alignment.centerLeft,
                  child: MelaPill(
                    label: 'You rated this visit ✓',
                    tone: PillTone.leaf,
                  ),
                ),
            ],
            if (b.canCancel && b.upcoming)
              Align(
                alignment: Alignment.centerRight,
                child: busy
                    ? const Padding(
                        padding: EdgeInsets.all(8),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accent,
                          ),
                        ),
                      )
                    : TextButton(
                        key: Key('spaBooking_cancel_${b.id}'),
                        onPressed: () async {
                          final bloc = context.read<MyBookingsBloc>();
                          final ok = await AppInfoSheet.show(
                            context,
                            title: 'Cancel this booking?',
                            message: b.status == 'pending_payment'
                                ? 'Nothing was charged yet.'
                                : free
                                ? 'You get a full refund — you’re cancelling in time.'
                                : 'It’s close to your slot, so this one isn’t refunded.',
                            actionLabel: 'Yes, cancel',
                          );
                          if (ok) bloc.add(SpaBookingCancelPressed(b.id));
                        },
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({required this.t});
  final TicketItem t;

  @override
  Widget build(BuildContext context) {
    final when = t.startAt == null
        ? ''
        : DateFormat('EEE, d MMM · h:mm a').format(t.startAt!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MelaCard(
        key: Key('ticket_${t.id}'),
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 60,
                height: 60,
                child: ArtImage(
                  url: t.photo.isEmpty ? null : t.photo,
                  seed: t.eventTitle.length,
                  icon: Icons.celebration_rounded,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.eventTitle,
                    style: const TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    [when, t.venue].where((x) => x.isNotEmpty).join(' · '),
                    style: MelaText.muted(context, size: 12),
                  ),
                  Text(
                    '${_statusLabel(t.status)} · ${t.quantity} × ticket · code ${t.code}',
                    style: MelaText.muted(context, size: 12),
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
