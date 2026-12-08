import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:rasa/core/widgets/ticket_border.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/core/widgets/value_row.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/stay_days.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stay_words.dart';
import '../../widgets/stays_failure_message.dart';
import '../bloc/stay_detail_bloc.dart';

Future<void> _pickDates(BuildContext context, StayDetailState state) async {
  final bloc = context.read<StayDetailBloc>();
  final today = DateTime.now();
  final start = DateTime(today.year, today.month, today.day);
  final unavailable = state.detail?.unavailable ?? const <NightRange>[];
  bool taken(DateTime day) {
    final d = isoDay(day);
    return unavailable.any(
      (r) => d.compareTo(r.from) >= 0 && d.compareTo(r.to) < 0,
    );
  }

  final picked = await showDateRangePicker(
    context: context,
    firstDate: start,
    lastDate: start.add(const Duration(days: 365)),
    helpText: context.l10n.stays.pickYourNights,
    saveText: context.l10n.common.done,
    selectableDayPredicate: (day, from, to) =>
        !taken(day) || (from != null && to == null),
  );
  if (picked == null || !picked.end.isAfter(picked.start)) return;
  bloc.add(StayDatesPicked(isoDay(picked.start), isoDay(picked.end)));
}

/// The nights, the guests and what they come to: a slip that tears between
/// the dates and the bill.
class StayBookingBlock extends StatelessWidget {
  const StayBookingBlock({super.key, required this.state});

  final StayDetailState state;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final s = state;
    final detail = s.detail!;
    final quote = s.quote;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: words.yourStayTitle),
          const SizedBox(height: AppSpace.md),
          _Dates(state: s, onTap: () => _pickDates(context, s)),
          DecoratedBox(
            decoration: ShapeDecoration(
              shape: const TicketHalfBorder(upper: false),
              shadows: AppTones.of(context).lifted,
            ),
            child: Material(
              color: colors.surfaceContainerLow,
              shape: TicketHalfBorder(
                upper: false,
                side: BorderSide(color: colors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TearLine(color: colors.outline),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.page,
                      AppSpace.md,
                      AppSpace.page,
                      AppSpace.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CountStepper(
                          label: words.guestCount(s.guests),
                          showValue: false,
                          value: s.guests,
                          min: 1,
                          max: detail.card.maxGuests,
                          lessTooltip: words.fewerGuests,
                          moreTooltip: words.moreGuests,
                          lessKey: const Key('stay_guestsMinus'),
                          moreKey: const Key('stay_guestsPlus'),
                          onChanged: (n) => context.read<StayDetailBloc>().add(
                            StayGuestsPicked(n),
                          ),
                        ),
                        if (quote != null && quote.available) ...[
                          const SizedBox(height: AppSpace.xs),
                          StayPriceLines(price: quote.price),
                          const Divider(height: AppSpace.md),
                          ValueRow(
                            label: words.total,
                            value: inr(quote.price.totalMinor),
                            strong: true,
                            valueColor: AppTones.of(context).accentText,
                          ),
                        ],
                        if (!(quote?.instantBook ??
                            detail.card.instantBook)) ...[
                          const SizedBox(height: AppSpace.sm),
                          Text(
                            words.howBookingWorks,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The nights, as the top of the slip; a tap changes them.
class _Dates extends StatelessWidget {
  const _Dates({required this.state, required this.onTap});

  final StayDetailState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final s = state;
    final picked = s.checkIn != null && s.checkOut != null;
    return Semantics(
      button: true,
      label: [
        '${words.datesLabel}:',
        picked ? words.stayRange(s.checkIn!, s.checkOut!) : words.pickDates,
      ].join(' '),
      excludeSemantics: true,
      onTap: onTap,
      child: WinePanel(
        shape: const TicketHalfBorder(upper: true),
        padding: EdgeInsets.zero,
        shadow: false,
        child: InkWell(
          key: const Key('stay_pickDates'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.page),
            child: picked
                ? StayDays(
                    large: true,
                    checkIn: s.checkIn!,
                    checkOut: s.checkOut!,
                  )
                : Builder(
                    builder: (context) => Row(
                      children: [
                        const FireTile(icon: Icons.calendar_month_rounded),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            words.pickDates,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        Icon(
                          Icons.expand_more_rounded,
                          color: AppTones.of(context).art.champagne,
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

/// What a stay's price is made of, without its total.
class StayPriceLines extends StatelessWidget {
  const StayPriceLines({super.key, required this.price});

  final StayPrice price;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return Column(
      children: [
        ValueRow(
          label: words.nightsTimesPrice(inr(price.nightlyMinor), price.nights),
          value: inr(price.subtotalMinor),
        ),
        if (price.cleaningFeeMinor > 0)
          ValueRow(
            label: words.cleaningFee,
            value: inr(price.cleaningFeeMinor),
          ),
        if (price.gstMinor > 0)
          ValueRow(label: words.gst, value: inr(price.gstMinor)),
      ],
    );
  }
}

/// The price so far and the one way on: pick dates, or reserve.
class StayReserveBar extends StatelessWidget {
  const StayReserveBar({super.key, required this.state});

  final StayDetailState state;

  String? _contact(BuildContext context) {
    final phone = context.read<AuthBloc>().state.user?.phone;
    return phone == null ? null : '+$phone';
  }

  VoidCallback? _action(BuildContext context, StayDetail detail) {
    final s = state;
    if (s.canReserve) {
      return () => context.read<StayDetailBloc>().add(
        StayReservePressed(
          contact: _contact(context),
          description: context.l10n.stays.paymentDescription(detail.card.title),
        ),
      );
    }
    return s.checkIn == null && !detail.isMine
        ? () => _pickDates(context, s)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final s = state;
    final detail = s.detail!;
    final quote = s.quote;
    final priced = quote != null && quote.available;
    final problem = s.quoteFailure != null
        ? staysFailureMessage(
            context.l10n,
            s.quoteFailure,
            fallback: context.l10n.common.somethingBroke,
          )
        : s.datesTaken
        ? words.datesTaken
        : null;
    final label = detail.isMine
        ? words.yourListing
        : s.checkIn == null
        ? words.pickDates
        : (quote?.instantBook ?? detail.card.instantBook)
        ? words.reserve
        : words.request;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (problem != null)
          Semantics(
            liveRegion: true,
            child: Container(
              color: colors.errorContainer,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.page,
                vertical: AppSpace.md,
              ),
              child: Text(
                problem,
                key: const Key('stay_quoteError'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onErrorContainer,
                ),
              ),
            ),
          ),
        StickyActionBar(
          title: priced
              ? inr(quote.price.totalMinor)
              : inr(detail.card.pricePerNightMinor),
          caption: priced ? words.totalFor(quote.price.nights) : words.aNight,
          action: PrimaryButton(
            key: const Key('stay_reserve'),
            label: label,
            isLoading: s.reserving || s.quoting,
            onPressed: _action(context, detail),
          ),
        ),
      ],
    );
  }
}
