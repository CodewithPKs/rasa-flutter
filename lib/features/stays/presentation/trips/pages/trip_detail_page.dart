import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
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

  @override
  Widget build(BuildContext context) {
    return BlocListener<TripsBloc, TripsState>(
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
            'Your stay',
            style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
          ),
          actions: [
            IconButton(
              key: const Key('trip_sos'),
              tooltip: 'Safety & SOS',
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
                    errorMessage:
                        s.failure?.message ?? 'Couldn’t load this trip',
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
        Row(
          children: [
            MelaPill(
              key: const Key('trip_status'),
              label: t.status.label,
              tone: t.status.upcoming ? PillTone.leaf : PillTone.glass,
            ),
            const SizedBox(width: 8),
            Text('Booking ${t.code}', style: MelaText.muted(context, size: 12)),
          ],
        ),
        const SizedBox(height: 14),
        MelaCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stayRange(t.checkIn, t.checkOut),
                style: const TextStyle(
                  color: AppColors.fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Check-in from ${clock12(t.checkInFrom)} · check-out by ${clock12(t.checkOutBy)} · ${t.guests} guest${t.guests == 1 ? '' : 's'}',
                style: MelaText.muted(context, size: 12),
              ),
            ],
          ),
        ),
        if (t.status == TripStatus.requested) ...[
          const SizedBox(height: 12),
          _note(
            context,
            Icons.hourglass_top_rounded,
            'Paid ✅ The host has 24 hours to accept. If they don’t, you get a full refund automatically.',
          ),
        ],
        if (t.status == TripStatus.confirmed && t.checkInCode.isNotEmpty) ...[
          const SizedBox(height: 12),
          MelaCard(
            key: const Key('trip_code'),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Your check-in code',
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
                  'Show this to the host when you arrive.',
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
                    'Near ${t.landmark}',
                    style: MelaText.muted(context, size: 12),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (t.lat != null)
                      Expanded(
                        child: MelaButton(
                          key: const Key('trip_directions'),
                          label: 'Directions',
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
                          label: 'Call ${t.host!.firstName}',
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
                '${inr(t.price.nightlyMinor)} × ${t.price.nights} nights',
                inr(t.price.subtotalMinor),
              ),
              if (t.price.cleaningFeeMinor > 0)
                _price('Cleaning', inr(t.price.cleaningFeeMinor)),
              if (t.price.gstMinor > 0) _price('GST', inr(t.price.gstMinor)),
              const Divider(color: AppColors.line),
              _price('Total paid', inr(t.price.totalMinor), bold: true),
              if (t.refundMinor > 0)
                _price('Refunded', '− ${inr(t.refundMinor)}'),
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
            label: 'Cancel this stay',
            style: MelaButtonStyle.line,
            isLoading: s.busy,
            onPressed: () async {
              final ok = await AppInfoSheet.show(
                context,
                title: 'Cancel this stay?',
                message: t.status == TripStatus.confirmed
                    ? '${t.cancellationLine}. Any refund goes back to how you paid in 5–7 working days.'
                    : 'You get everything back — the host hasn’t accepted yet.',
                actionLabel: 'Yes, cancel',
              );
              if (ok) bloc.add(const TripCancelPressed('Cancelled in the app'));
            },
          ),
        ],
      ],
    );
  }

  /// Rate the stay; see my review and what the host said about me.
  Widget _reviews(BuildContext context, Trip t) {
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
            Text('How was your stay?', style: MelaText.h3(context)),
            Text(
              'Review by $until. It stays hidden until your host reviews you '
              'too — so nobody writes back in reply.',
              style: MelaText.muted(context, size: 12),
            ),
            const SizedBox(height: 10),
            MelaButton(
              key: const Key('trip_rate'),
              label: 'Rate your stay ⭐',
              onPressed: () async {
                final bloc = context.read<TripsBloc>();
                final messenger = ScaffoldMessenger.of(context);
                final saved = await RateSheet.show(
                  context,
                  target: ReviewTarget.stay,
                  id: t.id,
                  title: 'How was “${t.stayTitle}”?',
                  subtitle: stayRange(t.checkIn, t.checkOut),
                );
                if (saved == null) return;
                bloc.add(TripOpened(t.id, initial: t));
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      saved.publishedAt != null
                          ? 'Thanks! Both reviews are public now ⭐'
                          : 'Thanks! It shows once your host reviews too, or after $until.',
                    ),
                  ),
                );
              },
            ),
          ],
          if (r.mine != null) ...[
            Text('Your review', style: MelaText.muted(context, size: 12)),
            const SizedBox(height: 6),
            ReviewTile(review: r.mine!, target: ReviewTarget.stay),
            if (r.mine!.publishedAt == null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Hidden until your host reviews you, or after $until.',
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
              'What your host said',
              style: MelaText.muted(context, size: 12),
            ),
            const SizedBox(height: 6),
            ReviewTile(review: r.theirs!, target: ReviewTarget.guest),
          ],
          if (!r.canReview && r.mine == null && r.theirs == null)
            Text(
              'The review window for this stay has closed.',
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
