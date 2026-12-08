import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/ticket_border.dart';

import '../../domain/entities/event_entities.dart';
import 'event_format.dart';

/// An event as a paper ticket: the day on a stub of fire, then the title, the
/// hour and venue, and the price. Full width; any height.
class EventMiniCard extends StatelessWidget {
  const EventMiniCard({
    super.key,
    required this.event,
    required this.seed,
    required this.onTap,
    this.lead = false,
    this.detailed = false,
  });

  final Event event;

  /// Kept for callers; the row draws no seeded art.
  final int seed;
  final VoidCallback onTap;

  /// The first event of a programme: its title in the serif.
  final bool lead;

  /// Also says the city, how many are going and whether Nearby works there.
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final left = event.capacity - event.ticketsSold;
    final fewLeft = left > 0 && left <= 10;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final place = [
      event.venue,
      if (detailed) event.city,
    ].where((s) => s.isNotEmpty).join(', ');
    final extra = [
      if (detailed && event.ticketsSold > 0) words.going(event.ticketsSold),
      if (detailed && event.nearbyEnabled) words.nearby,
    ].join(' · ');

    final tones = AppTones.of(context);
    final stub = MediaQuery.textScalerOf(context).scale(74);

    return PressScale(
      child: Semantics(
        button: true,
        child: DecoratedBox(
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
            child: InkWell(
              onTap: onTap,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: stub,
                      child: EventDateStub(day: event.startAt),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpace.lg,
                          14,
                          14,
                          14,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: lead
                                  ? theme.textTheme.headlineMedium
                                  : theme.textTheme.headlineSmall?.copyWith(
                                      fontSize: 19,
                                      height: 1.2,
                                    ),
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              DateFormat('EEEE, h:mm a').format(event.startAt),
                              style: muted,
                            ),
                            if (place.isNotEmpty)
                              Text(
                                place,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: muted,
                              ),
                            const SizedBox(height: AppSpace.sm),
                            Row(
                              children: [
                                Text(
                                  eventPrice(words, event.priceMinor),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: tones.accentText,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpace.md),
                                Expanded(
                                  child: Text(
                                    fewLeft ? words.spotsLeft(left) : extra,
                                    textAlign: TextAlign.end,
                                    style: fewLeft
                                        ? muted?.copyWith(
                                            color: tones.warning,
                                            fontWeight: FontWeight.w600,
                                          )
                                        : muted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "12" over "Jan" on the part of the ticket that tears off.
class EventDateStub extends StatelessWidget {
  const EventDateStub({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: tones.art.fire),
      child: Stack(
        children: [
          Positioned.fill(
            child: HeatPattern(
              color: tones.onPhoto.withValues(alpha: 0.16),
              focus: Alignment.bottomLeft,
              gap: 12,
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('dd').format(day),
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
                  DateFormat.MMM().format(day),
                  style: text.labelLarge?.copyWith(color: tones.art.champagne),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
