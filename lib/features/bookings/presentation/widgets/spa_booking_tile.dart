import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/presentation/rate/widgets/rate_sheet.dart';

import '../../domain/entities/my_bookings.dart';
import '../bloc/my_bookings_bloc.dart';
import '../utils/bookings_format.dart';
import 'booking_tile.dart';

/// One spa booking, with what can be done about it: cancel it, or rate it
/// once it is over.
class SpaBookingTile extends StatelessWidget {
  const SpaBookingTile({
    super.key,
    required this.booking,
    required this.busy,
    this.lead = false,
    this.ahead = true,
  });

  final SpaBookingItem booking;

  /// Being cancelled right now.
  final bool busy;
  final bool lead;

  /// Still to come, rather than over or called off.
  final bool ahead;

  Future<void> _rate(BuildContext context) async {
    final words = context.l10n.bookings;
    final bloc = context.read<MyBookingsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final thanks = words.thanksForRating;
    final saved = await RateSheet.show(
      context,
      target: ReviewTarget.spaVisit,
      id: booking.id,
      title: words.howWas(booking.spaName),
      subtitle: '${booking.serviceName} · ${whenText(booking.scheduledAt)}',
    );
    if (saved == null) return;
    bloc.add(const MyBookingsOpened());
    messenger.showSnackBar(SnackBar(content: Text(thanks)));
  }

  Future<void> _cancel(BuildContext context) async {
    final words = context.l10n.bookings;
    final bloc = context.read<MyBookingsBloc>();
    final free = booking.freeCancelUntil?.isAfter(DateTime.now()) ?? false;
    final ok = await AppInfoSheet.show(
      context,
      title: words.cancelQuestion,
      message: booking.status == 'pending_payment'
          ? words.cancelNothingCharged
          : free
          ? words.cancelFullRefund
          : words.cancelNoRefund,
      actionLabel: words.yesCancel,
    );
    if (ok) bloc.add(SpaBookingCancelPressed(booking.id));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.bookings;
    final b = booking;
    return BookingTile(
      key: Key('spaBooking_${b.id}'),
      lead: lead,
      ahead: ahead,
      icon: Icons.spa_outlined,
      photo: b.spaPhoto,
      title: b.atHome ? '${b.serviceName} · ${words.atHome}' : b.serviceName,
      place: lead && b.spaPlace.isNotEmpty
          ? '${b.spaName}, ${b.spaPlace}'
          : b.spaName,
      at: b.scheduledAt,
      meta: [
        words.status(b.status),
        inr(b.totalMinor),
        if (b.refundMinor > 0) words.refunded(inr(b.refundMinor)),
      ].join(' · '),
      code: b.code,
      footer: _footer(context),
    );
  }

  Widget? _footer(BuildContext context) {
    final words = context.l10n.bookings;
    final b = booking;
    if (b.canReview) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpace.md),
        child: PrimaryButton(
          key: Key('spaBooking_rate_${b.id}'),
          label: words.rateVisit,
          leadingIcon: Icons.star_rounded,
          height: 48,
          onPressed: () => _rate(context),
        ),
      );
    }
    if (b.reviewed) {
      final success = AppTones.of(context).success;
      return Padding(
        padding: const EdgeInsets.only(top: AppSpace.xs),
        child: Row(
          children: [
            Icon(Icons.check_rounded, size: 16, color: success),
            const SizedBox(width: AppSpace.xs),
            Flexible(
              child: Text(
                words.youRatedThis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: success),
              ),
            ),
          ],
        ),
      );
    }
    if (!b.canCancel || !b.upcoming) return null;
    final ink = lead
        ? AppTones.of(context).art.champagne
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final action = SizedBox(
      height: 48,
      child: busy
          ? Center(
              widthFactor: 1,
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: ink),
              ),
            )
          : TextButton(
              key: Key('spaBooking_cancel_${b.id}'),
              style: TextButton.styleFrom(
                foregroundColor: ink,
                padding: lead ? null : const EdgeInsets.only(right: 16),
                alignment: Alignment.centerLeft,
              ),
              onPressed: () => _cancel(context),
              child: Text(context.l10n.common.cancel),
            ),
    );
    return lead
        ? action
        : Align(alignment: Alignment.centerLeft, child: action);
  }
}
