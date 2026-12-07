import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/features/payments/presentation/utils/payment_failure_message.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/presentation/rate/widgets/rate_sheet.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trips_page.dart';

import '../../domain/entities/my_bookings.dart';
import '../bloc/my_bookings_bloc.dart';
import '../utils/bookings_failure_message.dart';

String _inr(int minor) =>
    '₹${NumberFormat.decimalPattern('en_IN').format((minor / 100).round())}';

/// Spa bookings, event tickets, and a door to stays — one place.
class MyBookingsPage extends StatelessWidget {
  const MyBookingsPage({super.key});

  /// The snackbar line after a cancel.
  static String _noticeText(BuildContext context, MyBookingsState s) {
    final words = context.l10n.bookings;
    return switch (s.notice!) {
      MyBookingsNotice.cancelled =>
        s.refundMinor > 0
            ? words.cancelledWithRefund('₹${(s.refundMinor / 100).round()}')
            : words.cancelled,
      MyBookingsNotice.cancelFailed =>
        s.noticeFailure == null
            ? context.l10n.payments.somethingWentWrong
            : paymentFailureMessage(s.noticeFailure!, context.l10n),
    };
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.bookings;
    return BlocProvider(
      create: (_) => sl<MyBookingsBloc>()..add(const MyBookingsOpened()),
      child: DefaultTabController(
        length: 3,
        child: BlocListener<MyBookingsBloc, MyBookingsState>(
          listenWhen: (a, b) => a.tick != b.tick && b.notice != null,
          listener: (context, s) => ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(_noticeText(context, s)))),
          child: Scaffold(
            backgroundColor: AppColors.bg,
            appBar: AppBar(
              backgroundColor: AppColors.surface,
              iconTheme: const IconThemeData(color: AppColors.fg),
              title: Text(
                words.title,
                style: const TextStyle(
                  color: AppColors.fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
              bottom: TabBar(
                indicatorColor: AppColors.accent,
                labelColor: AppColors.accent,
                unselectedLabelColor: AppColors.muted,
                tabs: [
                  Tab(text: words.tabSpa),
                  Tab(text: words.tabEvents),
                  Tab(text: words.tabStays),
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
                      errorMessage: s.failure == null
                          ? words.loadFailed
                          : bookingsFailureMessage(s.failure!, context.l10n),
                      onReload: () => bloc.add(const MyBookingsOpened()),
                    );
                  }
                  return TabBarView(
                    children: [
                      _list(context, s.spa.isEmpty, words.noSpaBookings, [
                        for (final b in s.spa)
                          _SpaRow(b: b, busy: s.busyId == b.id),
                      ]),
                      _list(context, s.tickets.isEmpty, words.noTickets, [
                        for (final t in s.tickets) _TicketRow(t: t),
                      ]),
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
                                    words.openMyTrips,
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

class _SpaRow extends StatelessWidget {
  const _SpaRow({required this.b, required this.busy});
  final SpaBookingItem b;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.bookings;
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
                        b.atHome
                            ? '${b.serviceName} · ${words.atHome}'
                            : b.serviceName,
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
                        [
                          words.status(b.status),
                          _inr(b.totalMinor),
                          if (b.refundMinor > 0)
                            words.refunded(_inr(b.refundMinor)),
                        ].join(' · '),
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
                  label: words.rateVisit,
                  style: MelaButtonStyle.line,
                  height: 40,
                  onPressed: () async {
                    final bloc = context.read<MyBookingsBloc>();
                    final messenger = ScaffoldMessenger.of(context);
                    final thanks = words.thanksForRating;
                    final saved = await RateSheet.show(
                      context,
                      target: ReviewTarget.spaVisit,
                      id: b.id,
                      title: words.howWas(b.spaName),
                      subtitle: '${b.serviceName} · $when',
                    );
                    if (saved == null) return;
                    bloc.add(const MyBookingsOpened());
                    messenger.showSnackBar(SnackBar(content: Text(thanks)));
                  },
                )
              else
                Align(
                  alignment: Alignment.centerLeft,
                  child: MelaPill(
                    label: words.youRatedThis,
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
                            title: words.cancelQuestion,
                            message: b.status == 'pending_payment'
                                ? words.cancelNothingCharged
                                : free
                                ? words.cancelFullRefund
                                : words.cancelNoRefund,
                            actionLabel: words.yesCancel,
                          );
                          if (ok) bloc.add(SpaBookingCancelPressed(b.id));
                        },
                        child: Text(
                          context.l10n.common.cancel,
                          style: const TextStyle(color: AppColors.muted),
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
    final words = context.l10n.bookings;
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
                    '${words.status(t.status)} · '
                    '${words.ticketCount(t.quantity)} · '
                    '${words.ticketCode(t.code)}',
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
