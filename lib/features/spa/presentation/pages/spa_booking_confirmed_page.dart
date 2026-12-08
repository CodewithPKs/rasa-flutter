import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/widgets/ticket_border.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/buttons/button_pair.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';

import '../../domain/entities/booking.dart';
import '../utils/spa_format.dart';
import '../widgets/booking/fact_row.dart';
import '../widgets/celebration.dart';

/// Post-payment confirmation: a celebration, then the visit as a ticket with
/// its code, date and place.
class SpaBookingConfirmedPage extends StatelessWidget {
  const SpaBookingConfirmedPage({
    super.key,
    required this.booking,
    required this.spaName,
    required this.serviceName,
    required this.durationMin,
    required this.whenLabel,
    required this.whereLabel,
  });

  final Booking booking;
  final String spaName;
  final String serviceName;
  final int durationMin;
  final String whenLabel;
  final String whereLabel;

  @override
  Widget build(BuildContext context) => RepositoryProvider<ExternalActions>(
    create: (_) => sl(),
    child: Builder(builder: _page),
  );

  Widget _page(BuildContext context) {
    final words = context.l10n.spa;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Celebration(
                    title: words.bookingConfirmed,
                    body: words.detailsSent,
                  ),
                  // The ticket lies over the celebration's lower edge.
                  Transform.translate(
                    offset: const Offset(0, -84),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.page,
                      ),
                      child: Reveal(order: 4, child: _ticket(context)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.page,
                AppSpace.md,
                AppSpace.page,
                AppSpace.lg,
              ),
              child: ButtonPair(
                children: [
                  SecondaryButton(
                    key: const Key('spaConfirmed_share'),
                    label: words.share,
                    leadingIcon: Icons.ios_share_rounded,
                    onPressed: () => unawaited(
                      context.read<ExternalActions>().share(
                        words.shareBooking(
                          spa: spaName,
                          service: serviceName,
                          when: whenLabel,
                          where: whereLabel,
                        ),
                      ),
                    ),
                  ),
                  PrimaryButton(
                    key: const Key('spaConfirmed_home'),
                    label: words.backToHome,
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ticket(BuildContext context) {
    final words = context.l10n.spa;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WinePanel.fans(
          hot: true,
          shape: const TicketHalfBorder(upper: true),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpace.lg,
              runSpacing: AppSpace.sm,
              children: [
                _Big(label: words.bookingId, value: booking.code),
                _Big(label: words.paid, value: inr(booking.totalMinor)),
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: ShapeDecoration(
            shape: const TicketHalfBorder(upper: false),
            color: colors.surfaceContainerLow,
            shadows: tones.lifted,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TearLine(color: colors.outline),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(spaName, style: theme.textTheme.headlineMedium),
                    const SizedBox(height: AppSpace.xs),
                    TicketFact(
                      icon: Icons.event_rounded,
                      label: words.when,
                      value: whenLabel,
                    ),
                    TicketFact(
                      icon: Icons.place_rounded,
                      label: words.where,
                      value: whereLabel,
                    ),
                    TicketFact(
                      icon: Icons.spa_rounded,
                      label: words.service,
                      value: '$serviceName · ${words.minutes(durationMin)}',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A small name over a large serif value, on the ticket's hot half.
class _Big extends StatelessWidget {
  const _Big({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.labelLarge?.copyWith(color: tones.art.champagne),
          ),
          Text(
            value,
            style: text.headlineMedium?.copyWith(
              color: tones.onPhoto,
              fontFeatures: const [FontFeature.liningFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
