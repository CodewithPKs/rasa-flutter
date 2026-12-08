import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

import '../../domain/entities/stay_entities.dart';
import 'stay_words.dart';

/// A status in words beside a small dot. It wraps, so a long one in either
/// language is always read in full.
class StatusLine extends StatelessWidget {
  const StatusLine({super.key, required this.label, required this.color});

  /// Where a booking stands: sage when it is on, amber while somebody must
  /// act, grey once it is over.
  factory StatusLine.trip(BuildContext context, TripStatus status, {Key? key}) {
    final tones = AppTones.of(context);
    return StatusLine(
      key: key,
      label: context.l10n.stays.tripStatus(status),
      color: switch (status) {
        TripStatus.confirmed || TripStatus.checkedIn => tones.success,
        TripStatus.requested || TripStatus.pendingPayment => tones.warning,
        _ => Theme.of(context).colorScheme.onSurfaceVariant,
      },
    );
  }

  factory StatusLine.listing(
    BuildContext context,
    StayListingStatus status, {
    Key? key,
  }) {
    final tones = AppTones.of(context);
    final colors = Theme.of(context).colorScheme;
    return StatusLine(
      key: key,
      label: context.l10n.stays.listingStatus(status),
      color: switch (status) {
        StayListingStatus.live => tones.success,
        StayListingStatus.flagged => tones.warning,
        StayListingStatus.suspended => colors.error,
        _ => colors.onSurfaceVariant,
      },
    );
  }

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    final line = MediaQuery.textScalerOf(
      context,
    ).scale((style?.fontSize ?? 14) * (style?.height ?? 1.4));
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // As tall as one line of text, so the dot stays by the first.
        SizedBox(
          width: 8 + AppSpace.sm,
          height: line,
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox.square(
              dimension: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
        Flexible(
          child: Text(label, style: style?.copyWith(color: color)),
        ),
      ],
    );
  }
}
