import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/chips/filter_chip_button.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/stay_days.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stay_words.dart';
import '../bloc/stays_browse_bloc.dart';

/// When and how many, on the wine panel every search starts from.
class StaysSearchBlock extends StatelessWidget {
  const StaysSearchBlock({super.key, required this.search});

  final StaySearch search;

  Future<void> _pickDates(BuildContext context) async {
    final bloc = context.read<StaysBrowseBloc>();
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final from = parseDay(search.checkIn);
    final to = parseDay(search.checkOut);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: start,
      lastDate: start.add(const Duration(days: 365)),
      initialDateRange: from != null && to != null
          ? DateTimeRange(start: from, end: to)
          : null,
      helpText: context.l10n.stays.whenIsTheTrip,
      saveText: context.l10n.common.done,
    );
    if (picked == null || !picked.end.isAfter(picked.start)) return;
    bloc.add(StaysDatesChanged(isoDay(picked.start), isoDay(picked.end)));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final bloc = context.read<StaysBrowseBloc>();
    final dated = search.checkIn != null && search.checkOut != null;
    // With this context, above the panel: the picker keeps the page's theme.
    void pick() => _pickDates(context);
    return WinePanel(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        AppSpace.lg,
        AppSpace.md,
        AppSpace.md,
      ),
      child: Builder(
        builder: (context) {
          final text = Theme.of(context).textTheme;
          final art = AppTones.of(context).art;
          final well = BoxDecoration(
            color: art.night.withValues(alpha: 0.55),
            borderRadius: AppRadius.mdAll,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                child: Text(
                  words.whenIsTheTrip,
                  style: text.headlineMedium?.copyWith(color: art.champagne),
                ),
              ),
              const SizedBox(height: AppSpace.md),
              Semantics(
                button: true,
                child: Ink(
                  decoration: well,
                  child: InkWell(
                    key: const Key('stays_dates'),
                    onTap: pick,
                    borderRadius: AppRadius.mdAll,
                    child: dated
                        ? _PickedDates(search: search)
                        : Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                const FireTile(
                                  icon: Icons.calendar_month_rounded,
                                  size: 36,
                                ),
                                const SizedBox(width: AppSpace.md),
                                Expanded(
                                  child: Text(
                                    words.anyDates,
                                    style: text.titleMedium,
                                  ),
                                ),
                                Icon(
                                  Icons.expand_more_rounded,
                                  color: art.champagne,
                                ),
                                const SizedBox(width: AppSpace.sm),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              Ink(
                decoration: well,
                padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
                child: Row(
                  children: [
                    const FireTile(icon: Icons.group_rounded, size: 36),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: CountStepper(
                        label: words.guestCount(search.guests),
                        showValue: false,
                        value: search.guests,
                        min: 1,
                        max: 16,
                        lessTooltip: words.fewerGuests,
                        moreTooltip: words.moreGuests,
                        lessKey: const Key('stays_guestsMinus'),
                        moreKey: const Key('stays_guestsPlus'),
                        onChanged: (n) => bloc.add(StaysGuestsChanged(n)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The nights being searched, and a way to forget them.
class _PickedDates extends StatelessWidget {
  const _PickedDates({required this.search});

  final StaySearch search;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.lg,
      AppSpace.md,
      AppSpace.xs,
      AppSpace.md,
    ),
    child: Row(
      children: [
        Expanded(
          child: StayDays(checkIn: search.checkIn!, checkOut: search.checkOut!),
        ),
        IconButton(
          key: const Key('stays_clearDates'),
          tooltip: context.l10n.stays.clearDates,
          icon: const Icon(Icons.close_rounded, size: 20),
          onPressed: () => context.read<StaysBrowseBloc>().add(
            const StaysDatesChanged(null, null),
          ),
        ),
      ],
    ),
  );
}

/// Couple-friendly and the kind of home, in one line that scrolls sideways.
class StaysFilters extends StatelessWidget {
  const StaysFilters({super.key, required this.search});

  final StaySearch search;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final bloc = context.read<StaysBrowseBloc>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
      child: Row(
        spacing: AppSpace.sm,
        children: [
          FilterChipButton(
            key: const Key('stays_filterCouple'),
            label: words.coupleFriendly,
            showDropdownArrow: false,
            fillWhenSelected: true,
            selected: search.coupleFriendly,
            onPressed: () => bloc.add(
              StaysFilterChanged(
                coupleFriendly: !search.coupleFriendly,
                kind: search.kind,
              ),
            ),
          ),
          for (final k in StayKind.values)
            FilterChipButton(
              label: words.kind(k),
              showDropdownArrow: false,
              fillWhenSelected: true,
              selected: search.kind == k,
              onPressed: () => bloc.add(
                StaysFilterChanged(
                  coupleFriendly: search.coupleFriendly,
                  kind: search.kind == k ? null : k,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
