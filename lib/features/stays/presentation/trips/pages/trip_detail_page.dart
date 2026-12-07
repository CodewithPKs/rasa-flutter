import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:intl/intl.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/presentation/rate/widgets/rate_sheet.dart';
import 'package:rasa/features/reviews/presentation/widgets/review_tile.dart';
import 'package:rasa/features/safety/presentation/safety_center/pages/safety_center_page.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stay_words.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/trips_bloc.dart';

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
      child: const _TripView(),
    );
  }
}

class _TripView extends StatelessWidget {
  const _TripView();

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
    return BlocListener<TripsBloc, TripsState>(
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
            words.yourStay,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            IconButton(
              key: const Key('trip_sos'),
              tooltip: words.safetySos,
              icon: const Icon(Icons.sos_rounded, color: AppColors.danger),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SafetyCenterPage()),
              ),
            ),
          ],
        ),
        body: MelaBackground(
          child: BlocBuilder<TripsBloc, TripsState>(
            builder: (context, s) {
              final t = s.trip;
              if (t == null) {
                if (s.status == TripsStatus.failure) {
                  return ReloadWidget(
                    errorMessage: staysFailureMessage(
                      context.l10n,
                      s.failure,
                      fallback: words.loadTripFailed,
                    ),
                    onReload: () => Navigator.of(context).maybePop(),
                  );
                }
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                );
              }
              return _content(context, s, t);
            },
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, TripsState s, Trip t) {
    final words = context.l10n.stays;
    final bloc = context.read<TripsBloc>();
    final confirmed =
        t.status == TripStatus.confirmed ||
        t.status == TripStatus.checkedIn ||
        t.status == TripStatus.completed;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      children: [
        Text(t.stayTitle, style: MelaText.h2(context)),
        Text(t.stayPlace, style: MelaText.muted(context)),
        const SizedBox(height: 8),
        // Wraps (and the pill shrinks to fit), so a long status in either
        // language never overflows the line.
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: MelaPill(
                key: const Key('trip_status'),
                label: words.tripStatus(t.status),
                tone: t.status.upcoming ? PillTone.leaf : PillTone.glass,
              ),
            ),
            Text(
              words.bookingCode(t.code),
              style: MelaText.muted(context, size: 12),
            ),
          ],
        ),
        const SizedBox(height: 14),
        MelaCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                words.stayRange(t.checkIn, t.checkOut),
                style: const TextStyle(
                  color: AppColors.fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                [
                  words.checkInOut(
                    clock12(t.checkInFrom),
                    clock12(t.checkOutBy),
                  ),
                  words.guestCount(t.guests),
                ].join(' · '),
                style: MelaText.muted(context, size: 12),
              ),
            ],
          ),
        ),
        if (t.status == TripStatus.requested) ...[
          const SizedBox(height: 12),
          _note(context, Icons.hourglass_top_rounded, words.paidWaitingForHost),
        ],
        if (t.status == TripStatus.confirmed && t.checkInCode.isNotEmpty) ...[
          const SizedBox(height: 12),
          MelaCard(
            key: const Key('trip_code'),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  words.yourCheckInCode,
                  style: MelaText.muted(context, size: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  t.checkInCode,
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 8,
                  ),
                ),
                Text(
                  words.showCodeOnArrival,
                  style: MelaText.muted(context, size: 12),
                ),
              ],
            ),
          ),
        ],
        if (confirmed && t.addressLine.isNotEmpty) ...[
          const SizedBox(height: 12),
          MelaCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.addressLine,
                  key: const Key('trip_address'),
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (t.landmark.isNotEmpty)
                  Text(
                    words.nearLandmark(t.landmark),
                    style: MelaText.muted(context, size: 12),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (t.lat != null)
                      Expanded(
                        child: MelaButton(
                          key: const Key('trip_directions'),
                          label: words.directions,
                          icon: Icons.directions_rounded,
                          style: MelaButtonStyle.line,
                          onPressed: () =>
                              bloc.add(const TripDirectionsPressed()),
                        ),
                      ),
                    if (t.lat != null && (t.host?.phone ?? '').isNotEmpty)
                      const SizedBox(width: 10),
                    if ((t.host?.phone ?? '').isNotEmpty)
                      Expanded(
                        child: MelaButton(
                          key: const Key('trip_callHost'),
                          label: words.callName(t.host!.firstName),
                          icon: Icons.call_rounded,
                          style: MelaButtonStyle.line,
                          onPressed: () =>
                              bloc.add(const TripCallHostPressed()),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        MelaCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              _price(
                words.nightsTimesPrice(
                  inr(t.price.nightlyMinor),
                  t.price.nights,
                ),
                inr(t.price.subtotalMinor),
              ),
              if (t.price.cleaningFeeMinor > 0)
                _price(words.cleaningFee, inr(t.price.cleaningFeeMinor)),
              if (t.price.gstMinor > 0)
                _price(words.gst, inr(t.price.gstMinor)),
              const Divider(color: AppColors.line),
              _price(words.totalPaid, inr(t.price.totalMinor), bold: true),
              if (t.refundMinor > 0)
                _price(words.refunded, '− ${inr(t.refundMinor)}'),
            ],
          ),
        ),
        if (t.cancelReason.isNotEmpty) ...[
          const SizedBox(height: 10),
          _note(context, Icons.info_outline_rounded, t.cancelReason),
        ],
        if (t.status == TripStatus.completed) ...[
          const SizedBox(height: 12),
          _reviews(context, t),
        ],
        if (t.canCancel) ...[
          const SizedBox(height: 18),
          Text(t.cancellationLine, style: MelaText.muted(context, size: 12)),
          const SizedBox(height: 8),
          MelaButton(
            key: const Key('trip_cancel'),
            label: words.cancelThisStay,
            style: MelaButtonStyle.line,
            isLoading: s.busy,
            onPressed: () async {
              final ok = await AppInfoSheet.show(
                context,
                title: words.cancelStayQuestion,
                message: t.status == TripStatus.confirmed
                    ? words.cancelConfirmedBody(t.cancellationLine)
                    : words.cancelRequestedBody,
                actionLabel: words.yesCancel,
              );
              // The reason is saved with the booking for the record, the same
              // in every language; it is data, not a line on this screen.
              if (ok) bloc.add(const TripCancelPressed('Cancelled in the app'));
            },
          ),
        ],
      ],
    );
  }

  /// Rate the stay; see my review and what the host said about me.
  Widget _reviews(BuildContext context, Trip t) {
    final words = context.l10n.stays;
    final r = t.review;
    final until = r.openUntil == null
        ? ''
        : DateFormat('d MMM').format(r.openUntil!);
    return MelaCard(
      key: const Key('trip_reviews'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (r.canReview) ...[
            Text(words.howWasYourStay, style: MelaText.h3(context)),
            Text(
              words.reviewBy(until),
              style: MelaText.muted(context, size: 12),
            ),
            const SizedBox(height: 10),
            MelaButton(
              key: const Key('trip_rate'),
              label: words.rateYourStay,
              onPressed: () async {
                final bloc = context.read<TripsBloc>();
                final messenger = ScaffoldMessenger.of(context);
                final saved = await RateSheet.show(
                  context,
                  target: ReviewTarget.stay,
                  id: t.id,
                  title: words.howWasPlace(t.stayTitle),
                  subtitle: words.stayRange(t.checkIn, t.checkOut),
                );
                if (saved == null) return;
                bloc.add(TripOpened(t.id, initial: t));
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      saved.publishedAt != null
                          ? words.reviewsPublic
                          : words.reviewShowsAfterHost(until),
                    ),
                  ),
                );
              },
            ),
          ],
          if (r.mine != null) ...[
            Text(words.yourReview, style: MelaText.muted(context, size: 12)),
            const SizedBox(height: 6),
            ReviewTile(review: r.mine!, target: ReviewTarget.stay),
            if (r.mine!.publishedAt == null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  words.hiddenUntilHost(until),
                  style: MelaText.muted(context, size: 11),
                ),
              ),
          ],
          if (r.theirs != null) ...[
            if (r.mine != null || r.canReview)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: AppColors.line),
              ),
            Text(
              words.whatYourHostSaid,
              style: MelaText.muted(context, size: 12),
            ),
            const SizedBox(height: 6),
            ReviewTile(review: r.theirs!, target: ReviewTarget.guest),
          ],
          if (!r.canReview && r.mine == null && r.theirs == null)
            Text(
              words.reviewWindowClosed,
              style: MelaText.muted(context, size: 12),
            ),
        ],
      ),
    );
  }

  Widget _note(BuildContext context, IconData icon, String text) => MelaCard(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Icon(icon, color: AppColors.accent),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppColors.fg)),
        ),
      ],
    ),
  );

  Widget _price(String a, String b, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(
          child: Text(
            a,
            style: TextStyle(
              color: bold ? AppColors.fg : AppColors.muted,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          b,
          style: TextStyle(
            color: AppColors.fg,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
