import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_avatar.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';

import '../../../domain/entities/stay_entities.dart';
import 'package:rasa/core/widgets/buttons/button_pair.dart';
import '../../widgets/status_line.dart';
import '../../widgets/stay_days.dart';
import '../../widgets/stay_format.dart';
import '../bloc/host_home_bloc.dart';
import 'host_sheets.dart';

/// A guest who asked to come, or who is coming: who they are, when, what the
/// host earns, and the answer to give.
class HostBookingCard extends StatelessWidget {
  const HostBookingCard({super.key, required this.booking, required this.busy});

  final HostBooking booking;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final b = booking;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: AppCard(
        key: Key('host_booking_${b.id}'),
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Guest(booking: b),
            const SizedBox(height: AppSpace.md),
            Container(
              padding: const EdgeInsets.all(AppSpace.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                borderRadius: AppRadius.mdAll,
              ),
              child: StayDays(checkIn: b.checkIn, checkOut: b.checkOut),
            ),
            const SizedBox(height: AppSpace.sm),
            if (b.note.isNotEmpty) ...[
              Text('“${b.note}”', style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpace.sm),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${b.stayTitle} · ${words.guestCount(b.guests)}',
                    style: muted,
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(words.youEarnLabel, style: muted),
                      Text(
                        inr(b.hostEarningMinor),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: AppTones.of(context).accentText,
                          height: 1.1,
                          fontFeatures: const [FontFeature.liningFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // A request says so by the section it sits in.
            if (b.status != TripStatus.requested)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.xs),
                child: StatusLine.trip(context, b.status),
              ),
            if (b.status == TripStatus.requested)
              _RequestActions(booking: b, busy: busy),
            if (b.status == TripStatus.confirmed)
              _ArrivalActions(booking: b, busy: busy),
          ],
        ),
      ),
    );
  }
}

class _Guest extends StatelessWidget {
  const _Guest({required this.booking});

  final HostBooking booking;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final b = booking;
    return Row(
      children: [
        AppAvatar(
          name: b.guestFirstName,
          url: b.guestPhoto,
          size: 52,
          ring: b.guestVerified,
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      b.guestFirstName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  if (b.guestVerified) ...[
                    const SizedBox(width: AppSpace.xs),
                    Icon(
                      Icons.verified_outlined,
                      size: 18,
                      color: theme.colorScheme.secondary,
                      semanticLabel: words.guestVerified,
                    ),
                  ],
                ],
              ),
              Text(
                b.guestRatingCount > 0
                    ? words.guestRating(
                        b.guestRatingAvg.toStringAsFixed(1),
                        b.guestRatingCount,
                      )
                    : words.newGuestNoReviews,
                key: Key('host_guestRating_${b.id}'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RequestActions extends StatelessWidget {
  const _RequestActions({required this.booking, required this.busy});

  final HostBooking booking;
  final bool busy;

  Future<void> _decline(BuildContext context) async {
    final words = context.l10n.stays;
    final bloc = context.read<HostHomeBloc>();
    final reason = await askForReason(
      context,
      title: words.declineQuestion,
      hint: words.declineReasonHint,
      action: words.declineFullRefund,
      required: false,
    );
    if (reason != null) bloc.add(HostBookingDeclined(booking.id, reason));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: ButtonPair(
        minWidth: 120,
        children: [
          SecondaryButton(
            key: Key('host_decline_${booking.id}'),
            label: words.decline,
            height: 48,
            onPressed: busy ? null : () => _decline(context),
          ),
          PrimaryButton(
            key: Key('host_accept_${booking.id}'),
            label: words.accept,
            height: 48,
            isLoading: busy,
            onPressed: () => context.read<HostHomeBloc>().add(
              HostBookingAccepted(booking.id),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrivalActions extends StatelessWidget {
  const _ArrivalActions({required this.booking, required this.busy});

  final HostBooking booking;
  final bool busy;

  Future<void> _checkIn(BuildContext context) async {
    final bloc = context.read<HostHomeBloc>();
    final code = await askForCheckInCode(context);
    if (code != null) bloc.add(HostGuestCheckedIn(booking.id, code));
  }

  Future<void> _cancel(BuildContext context) async {
    final words = context.l10n.stays;
    final bloc = context.read<HostHomeBloc>();
    final reason = await askForReason(
      context,
      title: words.hostCancelQuestion,
      hint: words.hostCancelReasonHint,
      action: words.hostCancelFullRefund,
      required: true,
    );
    if (reason != null) bloc.add(HostBookingCancelled(booking.id, reason));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ButtonPair(
            minWidth: 120,
            children: [
              if (booking.guestPhone.isNotEmpty)
                SecondaryButton(
                  key: Key('host_call_${booking.id}'),
                  label: words.call,
                  leadingIcon: Icons.call_outlined,
                  height: 48,
                  onPressed: () => context.read<HostHomeBloc>().add(
                    HostCallGuestPressed(booking.guestPhone),
                  ),
                ),
              PrimaryButton(
                key: Key('host_checkIn_${booking.id}'),
                label: words.checkIn,
                height: 48,
                isLoading: busy,
                onPressed: () => _checkIn(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          TextButton(
            key: Key('host_cancel_${booking.id}'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
              minimumSize: const Size(48, 48),
            ),
            onPressed: busy ? null : () => _cancel(context),
            child: Text(words.cancelThisStay),
          ),
        ],
      ),
    );
  }
}
