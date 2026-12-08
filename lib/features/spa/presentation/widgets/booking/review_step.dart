import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/widgets/ticket_border.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/value_row.dart';

import '../../../domain/utils/spa_info.dart';
import '../../bloc/spa_detail_bloc.dart';
import '../../utils/spa_format.dart';
import '../spa_service_row.dart';
import 'fact_row.dart';
import 'place_step.dart';

/// What was chosen on one half of a ticket, every line of the price on the
/// other, before paying.
class ReviewStep extends StatelessWidget {
  const ReviewStep({super.key, required this.state, required this.address});

  final SpaDetailState state;

  /// The home address, used when the visit is at home.
  final String address;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.spa;
    final colors = Theme.of(context).colorScheme;
    return Reveal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WinePanel.fans(
            shape: const TicketHalfBorder(upper: true),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: _visit(context),
          ),
          DecoratedBox(
            decoration: ShapeDecoration(
              shape: const TicketHalfBorder(upper: false),
              color: colors.surfaceContainerLow,
              shadows: AppTones.of(context).lifted,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TearLine(color: colors.outline),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        words.priceDetails,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpace.sm),
                      _price(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _visit(BuildContext context) {
    final words = context.l10n.spa;
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final service = state.service!;
    final day = state.days[state.dayIndex];
    final home = state.mode == 'at_home';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          service.name,
          style: text.headlineLarge?.copyWith(color: tones.onPhoto),
        ),
        Text(
          words.minutes(service.durationMin),
          style: text.titleSmall?.copyWith(color: tones.art.champagne),
        ),
        const SizedBox(height: AppSpace.sm),
        TicketFact(
          onWine: true,
          icon: Icons.event_rounded,
          label: words.when,
          value: state.slot == null
              ? dayLabel(day)
              : '${dayLabel(day)}, ${formatClock(state.slot!)}',
        ),
        TicketFact(
          onWine: true,
          icon: home ? Icons.home_rounded : Icons.place_rounded,
          label: words.where,
          value: home ? address : fullAddress(state.detail!.spa),
        ),
        TicketFact(
          onWine: true,
          icon: Icons.person_rounded,
          label: words.therapist,
          value: therapistPrefLabel(words, state.pref),
        ),
      ],
    );
  }

  Widget _price(BuildContext context) {
    final words = context.l10n.spa;
    final quote = state.quote;
    if (quote == null && !state.quoteLoading) {
      return Row(
        children: [
          Expanded(
            child: Text(
              words.quoteFailed,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          TextButton(
            key: const Key('spaBooking_quoteRetry'),
            // Picking the same place again asks for the price again.
            onPressed: () =>
                context.read<SpaDetailBloc>().add(SpaModeSelected(state.mode)),
            child: Text(context.l10n.common.retry),
          ),
        ],
      );
    }
    if (quote == null || state.quoteLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpace.lg),
        child: LinearProgressIndicator(minHeight: 2),
      );
    }
    final price = quote.price;
    final success = AppTones.of(context).success;
    return Column(
      children: [
        ValueRow(label: quote.serviceName, value: inr(price.base)),
        if (price.homeVisitFee > 0)
          ValueRow(label: words.homeVisit, value: inr(price.homeVisitFee)),
        if (price.plusDiscount > 0)
          ValueRow(
            label: words.plusDiscount,
            value: '−${inr(price.plusDiscount)}',
            valueColor: success,
          ),
        if (price.coinsUsed > 0)
          ValueRow(
            label: words.coinsUsed,
            value: '−${inr(price.coinsUsed)}',
            valueColor: success,
          ),
        ValueRow(label: words.gst(price.gstPercent), value: inr(price.gst)),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpace.sm),
          child: Divider(),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                words.total,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            SpaPrice(
              price.total,
              large: true,
              color: AppTones.of(context).accentText,
            ),
          ],
        ),
      ],
    );
  }
}
