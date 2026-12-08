import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/widgets/ticket_border.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';

import '../utils/bookings_format.dart';
import 'booking_tile.dart';

/// What comes next, as a tall ticket: the place's photo with how long it is
/// till then, and a wine half to show at the door with the date and code.
class LeadTicket extends StatelessWidget {
  const LeadTicket({super.key, required this.tile});

  final BookingTile tile;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ClipPath(
        clipper: const ShapeBorderClipper(shape: TicketHalfBorder(upper: true)),
        child: SizedBox(
          height: MediaQuery.textScalerOf(context).scale(40) + 176,
          child: _photo(context),
        ),
      ),
      WinePanel.fans(
        shape: const TicketHalfBorder(upper: false),
        padding: EdgeInsets.zero,
        child: _door(context),
      ),
    ],
  );

  Widget _photo(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final left = countdown(tile.at, context.l10n.bookings);
    return Stack(
      fit: StackFit.expand,
      children: [
        AppNetworkImage(url: tile.photo, placeholderIcon: tile.icon),
        const PhotoScrim(top: true, strength: 0.94),
        if (left != null)
          Positioned(
            left: AppSpace.lg,
            top: AppSpace.lg,
            child: PhotoTag(
              label: left,
              icon: Icons.schedule_rounded,
              hot: true,
            ),
          ),
        Positioned(
          left: AppSpace.page,
          right: AppSpace.page,
          bottom: AppSpace.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tile.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: text.headlineMedium?.copyWith(color: tones.onPhoto),
              ),
              if (tile.place.isNotEmpty) ...[
                const SizedBox(height: AppSpace.xs),
                Text(
                  tile.place,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(color: tones.onPhoto),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _door(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final champagne = tones.art.champagne;
    final block = MediaQuery.textScalerOf(context).scale(66);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TearLine(color: champagne.withValues(alpha: 0.7)),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.page,
            AppSpace.lg,
            AppSpace.page,
            AppSpace.lg,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: AppRadius.mdAll,
                child: SizedBox.square(
                  dimension: block,
                  child: DateStub(at: tile.at, icon: tile.icon),
                ),
              ),
              const SizedBox(width: AppSpace.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tile.at != null)
                      Text(
                        dayAndTime(tile.at),
                        style: text.titleMedium?.copyWith(color: tones.onPhoto),
                      ),
                    Text(
                      tile.meta,
                      style: text.bodySmall?.copyWith(color: champagne),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (tile.code.isNotEmpty || tile.footer != null)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.page,
              vertical: AppSpace.sm,
            ),
            color: tones.art.night.withValues(alpha: 0.4),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpace.lg,
              children: [
                if (tile.code.isNotEmpty)
                  MergeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.bookings.code,
                            style: text.labelMedium?.copyWith(color: champagne),
                          ),
                          Text(
                            tile.code,
                            style: text.headlineMedium?.copyWith(
                              color: tones.onPhoto,
                              fontFeatures: const [FontFeature.liningFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ?tile.footer,
              ],
            ),
          ),
      ],
    );
  }
}
