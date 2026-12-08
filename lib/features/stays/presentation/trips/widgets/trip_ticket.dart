import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/widgets/ticket_border.dart';
import 'package:rasa/features/stays/presentation/widgets/boarding_pass.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/status_line.dart';
import '../../widgets/stay_days.dart';
import '../../widgets/stay_format.dart';

/// The trip as a boarding pass: the home and its days on wine, then, past the
/// tear, a champagne stub with the code to show at the door.
class TripTicket extends StatelessWidget {
  const TripTicket({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final t = trip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WinePanel(
          shape: const TicketHalfBorder(upper: true),
          padding: EdgeInsets.zero,
          shadow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TripHero(trip: t, statusKey: const Key('trip_status')),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.page,
                  AppSpace.lg,
                  AppSpace.page,
                  AppSpace.page,
                ),
                child: StayDays(
                  large: true,
                  checkIn: t.checkIn,
                  checkOut: t.checkOut,
                  from: words.fromTime(clock12(t.checkInFrom)),
                  by: words.byTime(clock12(t.checkOutBy)),
                ),
              ),
            ],
          ),
        ),
        _Stub(trip: t),
      ],
    );
  }
}

/// The home's photo with its name, its place and where the booking stands.
class TripHero extends StatelessWidget {
  const TripHero({super.key, required this.trip, this.statusKey});

  final Trip trip;
  final Key? statusKey;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return Theme(
      data: AppTheme.dark,
      child: Builder(
        builder: (context) {
          final text = Theme.of(context).textTheme;
          return Stack(
            children: [
              Positioned.fill(
                child: AppNetworkImage(
                  url: trip.stayPhoto,
                  // No icon: it would sit behind the name.
                  placeholder: ColoredBox(color: tones.art.wine),
                ),
              ),
              const Positioned.fill(child: PhotoScrim(strength: 1)),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: 190,
                  minWidth: double.infinity,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.page,
                    64,
                    AppSpace.page,
                    14,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.stayTitle,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: text.headlineLarge?.copyWith(
                          color: tones.onPhoto,
                          height: 1.1,
                        ),
                      ),
                      if (trip.stayPlace.isNotEmpty)
                        Text(
                          trip.stayPlace,
                          style: text.bodyMedium?.copyWith(
                            color: tones.onPhoto,
                          ),
                        ),
                      const SizedBox(height: AppSpace.xs),
                      StatusLine.trip(context, trip.status, key: statusKey),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stub extends StatelessWidget {
  const _Stub({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    final ink = art.night;
    final small = text.bodySmall?.copyWith(color: art.wine);
    final t = trip;
    final hasCode =
        t.status == TripStatus.confirmed && t.checkInCode.isNotEmpty;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: art.champagne,
        shape: const TicketHalfBorder(upper: false),
        shadows: tones.lifted,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TearLine(color: art.wine),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              14,
              AppSpace.page,
              AppSpace.page,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasCode)
                  Padding(
                    key: const Key('trip_code'),
                    padding: const EdgeInsets.only(bottom: AppSpace.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(words.yourCheckInCode, style: small),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            t.checkInCode,
                            style: text.titleLarge?.copyWith(
                              fontSize: 52,
                              height: 1.15,
                              letterSpacing: 14,
                              color: art.wine,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        Text(words.showCodeOnArrival, style: small),
                      ],
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: AppSpace.lg,
                    children: [
                      Text(
                        words.guestCount(t.guests),
                        style: text.titleSmall?.copyWith(color: ink),
                      ),
                      Text(
                        words.bookingCode(t.code),
                        style: text.titleSmall?.copyWith(color: ink),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                PassBars(code: t.code, color: ink),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
