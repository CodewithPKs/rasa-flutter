import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/utils/input_rules.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/sheets/option_tile.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/amenity_icon.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stay_words.dart';
import '../bloc/listing_editor_bloc.dart';
import 'editor_parts.dart';

/// What a night costs and what of it reaches the host.
class EditorPrice extends StatelessWidget {
  const EditorPrice({super.key, required this.draft, required this.onChanged});

  final StayDraft draft;
  final ValueChanged<StayDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final d = draft;
    final digits = [InputRules.digits];
    String rupees(int minor) => minor == 0 ? '' : '${minor ~/ 100}';
    int minor(String typed) => (int.tryParse(typed) ?? 0) * 100;
    final earn = (d.pricePerNightMinor * 0.85 / 100).round();
    return EditorSection(
      icon: Icons.currency_rupee_rounded,
      title: words.priceTitle,
      children: [
        LabelledTextField(
          key: const Key('editor_price'),
          label: words.priceLabel,
          hint: words.priceHint,
          value: rupees(d.pricePerNightMinor),
          maxLength: 6,
          validator: (v) => minor(v) < StayDraft.minPriceMinor
              ? context.l10n.common.atLeastNumber(inr(StayDraft.minPriceMinor))
              : null,
          type: TextInputType.number,
          formatters: digits,
          onChanged: (v) => onChanged(d.copyWith(pricePerNightMinor: minor(v))),
        ),
        LabelledTextField(
          key: const Key('editor_cleaning'),
          label: words.cleaningFeeLabel,
          value: rupees(d.cleaningFeeMinor),
          maxLength: 6,
          type: TextInputType.number,
          formatters: digits,
          onChanged: (v) => onChanged(d.copyWith(cleaningFeeMinor: minor(v))),
        ),
        if (d.pricePerNightMinor > 0)
          EditorNote(words.youEarnAbout(inr(earn * 100))),
      ],
    );
  }
}

class EditorAmenities extends StatelessWidget {
  const EditorAmenities({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  final StayDraft draft;
  final ValueChanged<StayDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final picked = draft.amenities;
    return EditorSection(
      icon: Icons.wifi_rounded,
      title: words.amenitiesTitle,
      children: [
        // The listing saves each amenity's apiValue, the same in every
        // language; only the chip's words follow the app language.
        EditorChips(
          options: StayAmenity.values,
          labelOf: words.amenity,
          iconOf: amenityIcon,
          isPicked: (a) => picked.contains(a.apiValue),
          onPicked: (a) => onChanged(
            draft.copyWith(
              amenities: picked.contains(a.apiValue)
                  ? (List.of(picked)..remove(a.apiValue))
                  : [...picked, a.apiValue],
            ),
          ),
        ),
      ],
    );
  }
}

class EditorRules extends StatelessWidget {
  const EditorRules({super.key, required this.draft, required this.onChanged});

  final StayDraft draft;
  final ValueChanged<StayDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final r = draft.rules;
    void set(StayRules rules) => onChanged(draft.copyWith(rules: rules));
    return EditorSection(
      icon: Icons.rule_rounded,
      title: words.houseRules,
      children: [
        Column(
          children: [
            EditorSwitch(
              key: const Key('editor_couple'),
              label: words.couplesWelcome,
              hint: words.couplesWelcomeHint,
              value: r.coupleFriendly,
              onChanged: (v) => set(r.copyWith(coupleFriendly: v)),
            ),
            const Divider(),
            EditorSwitch(
              key: const Key('editor_localIds'),
              label: words.localIdsAccepted,
              value: r.localIdsAccepted,
              onChanged: (v) => set(r.copyWith(localIdsAccepted: v)),
            ),
            const Divider(),
            EditorSwitch(
              key: const Key('editor_smoking'),
              label: words.smokingAllowed,
              value: r.smokingAllowed,
              onChanged: (v) => set(r.copyWith(smokingAllowed: v)),
            ),
            const Divider(),
            EditorSwitch(
              key: const Key('editor_pets'),
              label: words.petsWelcome,
              value: r.petsAllowed,
              onChanged: (v) => set(r.copyWith(petsAllowed: v)),
            ),
          ],
        ),
        EditorChips(
          label: words.checkInFrom,
          options: const ['12:00', '14:00', '16:00'],
          labelOf: clock12,
          isPicked: (t) => r.checkInFrom == t,
          onPicked: (t) => set(r.copyWith(checkInFrom: t)),
        ),
        EditorChips(
          label: words.checkOutBy,
          options: const ['10:00', '11:00', '12:00'],
          labelOf: clock12,
          isPicked: (t) => r.checkOutBy == t,
          onPicked: (t) => set(r.copyWith(checkOutBy: t)),
        ),
        LabelledTextField(
          key: const Key('editor_extraRules'),
          label: words.extraRulesLabel,
          hint: words.extraRulesHint,
          value: r.extra,
          maxLines: 2,
          maxLength: 600,
          onChanged: (v) => set(r.copyWith(extra: v)),
        ),
        EditorNote(words.alwaysRules),
      ],
    );
  }
}

/// How long, how fast, and what happens when a guest cancels.
class EditorBooking extends StatelessWidget {
  const EditorBooking({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  final StayDraft draft;
  final ValueChanged<StayDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final d = draft;
    return EditorSection(
      icon: Icons.calendar_month_rounded,
      title: words.bookingTitle,
      gap: AppSpace.xs,
      children: [
        EditorCount(
          label: words.minNights,
          value: d.minNights,
          min: 1,
          max: 30,
          onChanged: (v) => onChanged(d.copyWith(minNights: v)),
        ),
        EditorCount(
          label: words.maxNights,
          value: d.maxNights,
          min: 1,
          max: 90,
          onChanged: (v) => onChanged(d.copyWith(maxNights: v)),
        ),
        EditorSwitch(
          key: const Key('editor_instant'),
          label: words.instantBook,
          hint: d.instantBook ? words.instantBookOn : words.instantBookOff,
          value: d.instantBook,
          onChanged: (v) => onChanged(d.copyWith(instantBook: v)),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.lg, bottom: AppSpace.xs),
          child: Text(
            words.cancellationPolicy,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        for (final p in CancellationPolicyKind.values)
          OptionTile(
            key: Key('editor_policy_${p.apiValue}'),
            label: words.policyName(p),
            subtitle: words.policyLine(p),
            selected: d.cancellationPolicy == p,
            onTap: () => onChanged(d.copyWith(cancellationPolicy: p)),
          ),
      ],
    );
  }
}

/// Nights the host keeps for themselves; only once the listing exists.
class EditorBlockedNights extends StatelessWidget {
  const EditorBlockedNights({super.key, required this.blocked});

  final List<NightRange> blocked;

  Future<void> _block(BuildContext context) async {
    final bloc = context.read<ListingEditorBloc>();
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: start,
      lastDate: start.add(const Duration(days: 365)),
      helpText: context.l10n.stays.notHostingNights,
      saveText: context.l10n.stays.block,
    );
    if (picked == null || !picked.end.isAfter(picked.start)) return;
    bloc.add(
      BlockedDatesChanged([
        ...blocked,
        NightRange(from: isoDay(picked.start), to: isoDay(picked.end)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return EditorSection(
      icon: Icons.event_busy_rounded,
      title: words.blockedNightsTitle,
      hint: words.blockedNightsHint,
      gap: AppSpace.sm,
      children: [
        for (final r in blocked)
          Row(
            children: [
              Expanded(
                child: Text(
                  words.stayRange(r.from, r.to),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              IconButton(
                tooltip: words.unblock,
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () => context.read<ListingEditorBloc>().add(
                  BlockedDatesChanged(blocked.where((x) => x != r).toList()),
                ),
              ),
            ],
          ),
        SecondaryButton(
          key: const Key('editor_blockDates'),
          label: words.blockNights,
          leadingIcon: Icons.event_busy_outlined,
          onPressed: () => _block(context),
        ),
      ],
    );
  }
}
