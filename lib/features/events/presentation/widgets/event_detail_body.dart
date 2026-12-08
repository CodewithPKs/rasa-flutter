import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';
import 'package:rasa/core/widgets/heat_banner.dart';
import 'package:rasa/core/widgets/heat_ribbon.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/core/widgets/ticket_border.dart';

import '../../domain/entities/event_entities.dart';
import '../bloc/event_detail_bloc.dart';
import '../pages/nearby_page.dart';
import 'event_poster.dart';

/// Everything about one event under its photo: first the rest of the poster,
/// then who comes, the tickets and the rules.
class EventDetailBody extends StatelessWidget {
  const EventDetailBody({
    super.key,
    required this.event,
    required this.quantity,
  });

  final Event event;

  /// Tickets chosen so far.
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final theme = Theme.of(context);
    final e = event;
    const gap = SizedBox(height: AppSpace.lg);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PosterFoot(event: e),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.page,
            AppSpace.page,
            AppSpace.page,
            AppSpace.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (e.description.trim().isNotEmpty) ...[
                Text(e.description.trim(), style: theme.textTheme.bodyLarge),
                gap,
              ],
              Reveal(order: 1, child: _TicketPicker(quantity: quantity)),
              gap,
              Reveal(order: 2, child: _Crowd(event: e)),
              if (e.nearbyEnabled) ...[
                gap,
                Reveal(
                  order: 3,
                  child: HeatBanner(
                    key: const Key('event_nearby'),
                    title: words.nearbyWorksHere,
                    body: words.nearbyWorksHereHint,
                    icon: Icons.radar_rounded,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => NearbyPage(
                          eventId: e.id,
                          lng: e.lng,
                          lat: e.lat,
                          eventTitle: e.title,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (e.houseRules.isNotEmpty) ...[
                const SizedBox(height: AppSpace.section),
                SectionHeader(title: words.houseRules),
                const SizedBox(height: AppSpace.sm),
                for (final (i, rule) in e.houseRules.indexed)
                  FireFact(
                    leading: FireTile(number: i + 1, size: 32),
                    title: rule,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The printed half of the poster: a ribbon across the seam, the name as large
/// as it goes, the day and the place. It tears off along its lower edge.
class _PosterFoot extends StatelessWidget {
  const _PosterFoot({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final ink = tones.onPhoto;
    final e = event;
    return ColoredBox(
      color: tones.art.wine,
      child: Stack(
        children: [
          Positioned.fill(
            child: HeatPattern(
              color: tones.art.pink.withValues(alpha: 0.28),
              focus: const Alignment(0.9, 0.5),
              lips: 90,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HeatRibbon(
                text: [
                  DateFormat('EEEE').format(e.startAt),
                  if (e.city.isNotEmpty) e.city,
                ].join(', '),
                height: 36,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.page,
                  AppSpace.sm,
                  AppSpace.page,
                  AppSpace.xxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        e.title,
                        style: text.displayMedium?.copyWith(
                          color: tones.art.champagne,
                          height: 1.04,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Row(
                      children: [
                        // With no photo the date already fills the header.
                        if (e.photos.isNotEmpty) ...[
                          ExcludeSemantics(
                            child: BigDate(day: e.startAt, size: 72),
                          ),
                          const SizedBox(width: AppSpace.lg),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat('h:mm a').format(e.startAt),
                                style: text.titleLarge?.copyWith(color: ink),
                              ),
                              Text(
                                DateFormat('EEEE, d MMMM').format(e.startAt),
                                style: text.bodySmall?.copyWith(color: ink),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Row(
                      children: [
                        Icon(
                          Icons.place_rounded,
                          size: 20,
                          color: tones.art.champagne,
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: Text(
                            [
                              e.venue,
                              e.city,
                            ].where((s) => s.isNotEmpty).join(', '),
                            style: text.titleSmall?.copyWith(color: ink),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 7,
            child: CustomPaint(
              painter: _Perforation(Theme.of(context).colorScheme.surface),
            ),
          ),
        ],
      ),
    );
  }
}

/// Half-round bites of the page's colour along the lower edge.
class _Perforation extends CustomPainter {
  const _Perforation(this.page);

  final Color page;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final bites = (size.width / 20).ceil();
    final step = size.width / bites;
    final paint = Paint()..color = page;
    for (var i = 0; i < bites; i++) {
      canvas.drawCircle(Offset(step * (i + 0.5), size.height), 6, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Perforation old) => old.page != page;
}

/// How many tickets, on a ticket: its stub counts along.
class _TicketPicker extends StatelessWidget {
  const _TicketPicker({required this.quantity});

  final int quantity;

  static const double _stub = 84;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const TicketBorder(stub: _stub),
        shadows: tones.lifted,
      ),
      child: Material(
        color: theme.colorScheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: TicketBorder(
          stub: _stub,
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: _stub,
                constraints: const BoxConstraints(minHeight: 88),
                alignment: Alignment.center,
                decoration: BoxDecoration(gradient: tones.art.fire),
                child: ExcludeSemantics(
                  child: AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.change),
                    transitionBuilder: (child, t) => ScaleTransition(
                      scale: t,
                      child: FadeTransition(opacity: t, child: child),
                    ),
                    child: Text(
                      '×$quantity',
                      key: ValueKey(quantity),
                      textScaler: TextScaler.noScaling,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: tones.onPhoto,
                        height: 1,
                        fontFeatures: const [FontFeature.liningFigures()],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.lg,
                    AppSpace.md,
                    AppSpace.sm,
                    AppSpace.md,
                  ),
                  child: CountStepper(
                    label: words.ticketsFor(quantity),
                    caption: words.maxTickets(4),
                    value: quantity,
                    showValue: false,
                    min: 1,
                    max: 4,
                    lessTooltip: words.fewerTickets,
                    moreTooltip: words.moreTickets,
                    lessKey: const Key('event_fewer'),
                    moreKey: const Key('event_more'),
                    onChanged: (next) => context.read<EventDetailBloc>().add(
                      EventQtyChanged(next - quantity),
                    ),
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

/// How full the room is, for whom, and what to bring.
class _Crowd extends StatelessWidget {
  const _Crowd({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.events;
    final theme = Theme.of(context);
    final e = event;
    final left = e.capacity - e.ticketsSold;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.sm,
      ),
      child: Column(
        children: [
          FireFact(
            leading: HeatRing(
              size: 48,
              stroke: 5,
              gap: 2,
              value: e.capacity > 0 ? e.ticketsSold / e.capacity : 0,
              child: Icon(
                Icons.groups_rounded,
                size: 20,
                color: theme.colorScheme.onSurface,
              ),
            ),
            title: [
              words.going(e.ticketsSold),
              if (e.capacity > 0)
                left > 0 ? words.spotsRemaining(left) : words.soldOut,
            ].join(' · '),
            subtitle: words.ageRange(e.minAge, e.maxAge),
          ),
          FireFact(
            leading: const SizedBox(
              width: 48,
              child: Center(child: FireTile(icon: Icons.badge_rounded)),
            ),
            title: words.photoIdAtDoor,
            subtitle: words.nameMustMatch,
          ),
        ],
      ),
    );
  }
}
