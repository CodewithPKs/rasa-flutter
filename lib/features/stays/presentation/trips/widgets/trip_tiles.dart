import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';
import 'package:rasa/core/widgets/ticket_border.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/status_line.dart';
import '../../widgets/stay_days.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stay_words.dart';
import 'trip_ticket.dart';

/// The stay that comes next, as its boarding pass: the home's photo, then the
/// two days on the part below the tear.
class NextTripTile extends StatelessWidget {
  const NextTripTile({super.key, required this.trip, required this.onTap});

  final Trip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return PressScale(
      child: Semantics(
        button: true,
        child: GestureDetector(
          key: Key('trip_${trip.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Material(
                color: tones.art.night,
                shape: const TicketHalfBorder(upper: true),
                clipBehavior: Clip.antiAlias,
                child: TripHero(trip: trip),
              ),
              WinePanel(
                shape: const TicketHalfBorder(upper: false),
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    TearLine(color: tones.art.champagne),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.page,
                        AppSpace.md,
                        AppSpace.page,
                        AppSpace.lg,
                      ),
                      child: StayDays(
                        checkIn: trip.checkIn,
                        checkOut: trip.checkOut,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Any other stay: a ticket whose stub is the home's photo and its first day.
/// Once it is over ([past]) the photo has lost its colour.
class TripRow extends StatelessWidget {
  const TripRow({
    super.key,
    required this.trip,
    required this.onTap,
    this.past = false,
  });

  final Trip trip;
  final VoidCallback onTap;
  final bool past;

  static const double _stub = 96;

  static const _grey = ColorFilter.matrix(<double>[
    0.213, 0.715, 0.072, 0, 0, //
    0.213, 0.715, 0.072, 0, 0, //
    0.213, 0.715, 0.072, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final photo = AppNetworkImage(
      url: trip.stayPhoto,
      placeholderIcon: Icons.cottage_outlined,
    );
    return PressScale(
      child: Semantics(
        button: true,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: const TicketBorder(stub: _stub),
            shadows: tones.lifted,
          ),
          child: Material(
            color: colors.surfaceContainerLow,
            clipBehavior: Clip.antiAlias,
            shape: TicketBorder(
              stub: _stub,
              side: BorderSide(color: colors.outlineVariant),
            ),
            child: InkWell(
              key: Key('trip_${trip.id}'),
              onTap: onTap,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: _stub,
                    child: past
                        ? ColorFiltered(colorFilter: _grey, child: photo)
                        : photo,
                  ),
                  const Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: _stub,
                    child: PhotoScrim(),
                  ),
                  Positioned(
                    left: AppSpace.md,
                    bottom: AppSpace.sm,
                    child: ExcludeSemantics(child: _StubDay(trip.checkIn)),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 108),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        _stub + AppSpace.lg,
                        14,
                        14,
                        14,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            trip.stayTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 19,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            context.l10n.stays.stayRange(
                              trip.checkIn,
                              trip.checkOut,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpace.xs),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: StatusLine.trip(context, trip.status),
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
    );
  }
}

class _StubDay extends StatelessWidget {
  const _StubDay(this.day);

  final String day;

  @override
  Widget build(BuildContext context) {
    final date = parseDay(day);
    if (date == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DateFormat('d').format(date),
          textScaler: TextScaler.noScaling,
          style: text.displaySmall?.copyWith(
            height: 1,
            color: tones.onPhoto,
            fontFeatures: const [FontFeature.liningFigures()],
          ),
        ),
        Text(
          DateFormat.MMM().format(date),
          textScaler: TextScaler.noScaling,
          style: text.labelLarge?.copyWith(color: tones.art.champagne),
        ),
      ],
    );
  }
}
