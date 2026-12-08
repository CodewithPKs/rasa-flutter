import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';

import '../../domain/entities/event_entities.dart';
import 'event_format.dart';

/// "12" as tall as a headliner's name, with "Jan" hanging on its shoulder.
class BigDate extends StatelessWidget {
  const BigDate({super.key, required this.day, this.size = 96, this.color});

  final DateTime day;

  /// Of the number; it never grows with the text size, the words do.
  final double size;

  /// Of the number; the month stays champagne.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('dd').format(day),
            textScaler: TextScaler.noScaling,
            style: text.displayLarge?.copyWith(
              fontSize: size,
              height: 1,
              letterSpacing: -size * 0.04,
              color: color ?? tones.onPhoto,
              fontFeatures: const [FontFeature.liningFigures()],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: size * 0.08, top: size * 0.14),
            child: Text(
              DateFormat.MMM().format(day),
              textScaler: TextScaler.noScaling,
              style: text.headlineMedium?.copyWith(
                fontSize: size * 0.3,
                height: 1,
                color: color == null ? tones.art.champagne : color!,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The event that leads the night's programme, as the poster on the wall.
class EventLeadPoster extends StatelessWidget {
  const EventLeadPoster({super.key, required this.event, required this.onTap});

  final Event event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final ink = tones.onPhoto;
    final e = event;
    final left = e.capacity - e.ticketsSold;
    final few = left > 0 && left <= 10;
    final place = [e.venue, e.city].where((s) => s.isNotEmpty).join(', ');
    final line = text.bodyMedium?.copyWith(color: ink);
    return PressScale(
      child: Semantics(
        button: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgAll,
            boxShadow: tones.lifted,
          ),
          child: Material(
            color: tones.art.wine,
            borderRadius: AppRadius.lgAll,
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: e.firstPhoto == null
                      ? const _Night()
                      : AppNetworkImage(
                          url: e.firstPhoto,
                          placeholder: const _Night(),
                        ),
                ),
                const Positioned.fill(
                  child: PhotoScrim(top: true, strength: 0.96),
                ),
                LayoutBuilder(
                  builder: (context, box) => ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: box.maxWidth,
                      minHeight: math.min(box.maxWidth * 1.12, 440),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.page,
                        14,
                        AppSpace.page,
                        AppSpace.page,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BigDate(day: e.startAt),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppSpace.lg),
                              Text(
                                e.title,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: text.displaySmall?.copyWith(
                                  color: ink,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(height: AppSpace.sm),
                              Text(
                                DateFormat('EEEE, h:mm a').format(e.startAt),
                                style: line?.copyWith(
                                  color: tones.art.champagne,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (place.isNotEmpty)
                                Text(
                                  place,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: line,
                                ),
                              const SizedBox(height: AppSpace.md),
                              Wrap(
                                spacing: AppSpace.md,
                                runSpacing: AppSpace.sm,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  PhotoTag(
                                    hot: true,
                                    icon: Icons.local_activity_rounded,
                                    label: eventPrice(words, e.priceMinor),
                                  ),
                                  if (few)
                                    PhotoTag(
                                      icon: Icons.local_fire_department_rounded,
                                      label: words.spotsLeft(left),
                                    ),
                                  Text(
                                    [
                                      if (e.ticketsSold > 0)
                                        words.going(e.ticketsSold),
                                      if (e.nearbyEnabled) words.nearby,
                                    ].join(' · '),
                                    style: text.bodySmall?.copyWith(color: ink),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(onTap: onTap),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Behind a poster with no photo: wine into fire, with the waves.
class _Night extends StatelessWidget {
  const _Night();

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: tones.art.fire),
      child: HeatPattern(
        color: tones.onPhoto.withValues(alpha: 0.2),
        focus: const Alignment(0.9, -0.5),
        lips: 120,
      ),
    );
  }
}

/// Stands in for a missing photo on the event's page: the date, set like a
/// printed poster on the page's own warmth.
class EventPoster extends StatelessWidget {
  const EventPoster({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    return ColoredBox(
      color: tones.aura,
      child: Stack(
        children: [
          Positioned.fill(
            child: HeatPattern(
              color: tones.accentText.withValues(alpha: 0.3),
              focus: const Alignment(0.7, 0.3),
              lips: 110,
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.page,
                0,
                AppSpace.page,
                AppSpace.lg,
              ),
              child: ExcludeSemantics(
                child: BigDate(
                  day: day,
                  size: 112,
                  color: theme.textTheme.displayLarge?.color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
