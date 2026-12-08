import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/art/deco_pattern.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/ticket_border.dart';

import '../utils/bookings_format.dart';
import 'lead_ticket.dart';

/// A spa booking or an event ticket in My bookings, as a paper ticket: the
/// date on a stub, then what and where. The next one ([lead]) is a tall
/// ticket with its photo, see [LeadTicket].
class BookingTile extends StatelessWidget {
  const BookingTile({
    super.key,
    required this.icon,
    required this.photo,
    required this.title,
    required this.place,
    required this.at,
    required this.meta,
    this.code = '',
    this.lead = false,
    this.ahead = true,
    this.footer,
  });

  /// In place of a missing date or photo.
  final IconData icon;
  final String photo;
  final String title;
  final String place;
  final DateTime? at;

  /// Its status, price and so on.
  final String meta;

  /// What to show at the door; only on the [lead] one.
  final String code;
  final bool lead;

  /// Still to come: its stub is in fire, a past one's in wine.
  final bool ahead;

  /// Rating, cancelling. On the [lead] one it lies on wine.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    if (lead) return LeadTicket(tile: this);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final stub = MediaQuery.textScalerOf(context).scale(74);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: TicketBorder(stub: stub),
        shadows: tones.lifted,
      ),
      child: Material(
        color: colors.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: TicketBorder(
          stub: stub,
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: stub,
                child: DateStub(at: at, icon: icon, photo: photo, ahead: ahead),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.lg, 14, 14, 14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 19,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      if (at != null) Text(dayAndTime(at), style: muted),
                      if (place.isNotEmpty)
                        Text(
                          place,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                      const SizedBox(height: 6),
                      Text(
                        meta,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: ahead
                              ? tones.accentText
                              : colors.onSurfaceVariant,
                        ),
                      ),
                      ?footer,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "12" over "Jan" in fire or wine, with the place's photo glowing through.
class DateStub extends StatelessWidget {
  const DateStub({
    super.key,
    required this.at,
    required this.icon,
    this.photo = '',
    this.ahead = true,
  });

  final DateTime? at;

  /// When there is no date.
  final IconData icon;
  final String photo;
  final bool ahead;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    final at = this.at;
    final tint = photo.isEmpty ? 1.0 : 0.84;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (photo.isNotEmpty) AppNetworkImage(url: photo),
        DecoratedBox(
          decoration: BoxDecoration(
            color: ahead ? null : art.wine.withValues(alpha: tint),
            gradient: ahead ? art.fire.withOpacity(tint) : null,
          ),
          child: DecoPattern(
            color: tones.onPhoto.withValues(alpha: 0.14),
            radius: 18,
          ),
        ),
        Center(
          child: at == null
              ? Icon(icon, size: 30, color: tones.onPhoto)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('dd').format(at),
                      maxLines: 1,
                      softWrap: false,
                      style: text.displaySmall?.copyWith(
                        height: 1,
                        color: tones.onPhoto,
                        fontFeatures: const [FontFeature.liningFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat.MMM().format(at),
                      style: text.labelLarge?.copyWith(color: art.champagne),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
