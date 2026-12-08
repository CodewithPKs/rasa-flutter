import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/core/widgets/value_row.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../detail/widgets/stay_about.dart';
import '../../detail/widgets/stay_booking.dart';
import 'package:rasa/core/widgets/buttons/button_pair.dart';
import '../../widgets/stay_format.dart';
import '../bloc/trips_bloc.dart';

/// Getting there: the exact address, directions, and the host to call.
class TripArrival extends StatelessWidget {
  const TripArrival({super.key, required this.trip});

  final Trip trip;

  /// The address arrives only once the host has said yes.
  static bool shownFor(Trip t) =>
      t.addressLine.isNotEmpty &&
      (t.status == TripStatus.confirmed ||
          t.status == TripStatus.checkedIn ||
          t.status == TripStatus.completed);

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final bloc = context.read<TripsBloc>();
    final host = trip.host;
    final buttons = [
      if (trip.lat != null)
        SecondaryButton(
          key: const Key('trip_directions'),
          label: words.directions,
          leadingIcon: Icons.directions_outlined,
          onPressed: () => bloc.add(const TripDirectionsPressed()),
        ),
      if (host != null && host.phone.isNotEmpty)
        SecondaryButton(
          key: const Key('trip_callHost'),
          label: words.callName(host.firstName),
          leadingIcon: Icons.call_outlined,
          onPressed: () => bloc.add(const TripCallHostPressed()),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Block(
          icon: Icons.place_rounded,
          title: words.addressTitle,
          children: [
            SelectableText(
              trip.addressLine,
              key: const Key('trip_address'),
              style: theme.textTheme.titleMedium,
            ),
            if (trip.landmark.isNotEmpty)
              Text(
                words.nearLandmark(trip.landmark),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            if (buttons.isNotEmpty) ...[
              const SizedBox(height: AppSpace.lg),
              ButtonPair(children: buttons),
            ],
          ],
        ),
        if (host != null) ...[
          const SizedBox(height: AppSpace.lg),
          HostLine(host: host),
        ],
      ],
    );
  }
}

class TripPayment extends StatelessWidget {
  const TripPayment({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final unpaid =
        trip.status == TripStatus.pendingPayment ||
        trip.status == TripStatus.abandoned;
    return _Block(
      icon: Icons.receipt_long_rounded,
      title: words.paymentTitle,
      children: [
        StayPriceLines(price: trip.price),
        const Divider(height: AppSpace.lg),
        ValueRow(
          label: unpaid ? words.total : words.totalPaid,
          value: inr(trip.price.totalMinor),
          strong: true,
          valueColor: AppTones.of(context).accentText,
        ),
        if (trip.refundMinor > 0)
          ValueRow(label: words.refunded, value: '− ${inr(trip.refundMinor)}'),
      ],
    );
  }
}

class TripCancellation extends StatelessWidget {
  const TripCancellation({super.key, required this.trip, required this.busy});

  final Trip trip;
  final bool busy;

  Future<void> _cancel(BuildContext context) async {
    final words = context.l10n.stays;
    final bloc = context.read<TripsBloc>();
    final ok = await AppInfoSheet.show(
      context,
      title: words.cancelStayQuestion,
      message: trip.status == TripStatus.confirmed
          ? words.cancelConfirmedBody(trip.cancellationLine)
          : words.cancelRequestedBody,
      actionLabel: words.yesCancel,
    );
    // The reason is saved with the booking for the record, the same in every
    // language; it is data, not a line on this screen.
    if (ok) bloc.add(const TripCancelPressed('Cancelled in the app'));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return _Block(
      icon: Icons.event_repeat_rounded,
      title: words.cancellationPolicy,
      children: [
        Text(
          trip.cancellationLine,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpace.lg),
        SecondaryButton(
          key: const Key('trip_cancel'),
          label: words.cancelThisStay,
          destructive: true,
          isLoading: busy,
          onPressed: () => _cancel(context),
        ),
      ],
    );
  }
}

/// One matter of the trip on its own card: a tile of fire, its name, the rest.
class _Block extends StatelessWidget {
  const _Block({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(AppSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FireHeading(icon: icon, title: title),
        const SizedBox(height: AppSpace.md),
        ...children,
      ],
    ),
  );
}
