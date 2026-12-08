import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/spa_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/section_header.dart';

import '../../bloc/spa_detail_bloc.dart';
import '../rich/pick_tile.dart';
import 'therapist_pick.dart';

/// Shorter than this is not an address a therapist can find.
const int kMinHomeAddress = 10;

/// The words for a therapist preference the server stores ('any', 'female'
/// or 'male').
String therapistPrefLabel(SpaStrings words, String pref) => switch (pref) {
  'female' => words.female,
  'male' => words.male,
  _ => words.anyTherapist,
};

/// At the spa or at home, and which therapist.
class PlaceStep extends StatelessWidget {
  const PlaceStep({
    super.key,
    required this.state,
    required this.address,
    required this.onAddress,
  });

  final SpaDetailState state;

  /// Asked for only when the visit is at home.
  final String address;
  final ValueChanged<String> onAddress;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.spa;
    final offered = state.homeVisitOffered;
    final send = context.read<SpaDetailBloc>().add;
    final team = state.detail!.therapists;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Reveal(
          child: IntrinsicHeight(
            child: Row(
              spacing: AppSpace.md,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Place(
                    key: const Key('spaBooking_mode_at_spa'),
                    icon: Icons.spa_rounded,
                    title: words.atTheSpa,
                    subtitle: state.detail!.spa.area,
                    selected: state.mode == 'at_spa',
                    onTap: () => send(const SpaModeSelected('at_spa')),
                  ),
                ),
                Expanded(
                  child: _Place(
                    key: const Key('spaBooking_mode_at_home'),
                    icon: Icons.home_rounded,
                    title: words.atMyHome,
                    subtitle: offered
                        ? words.homeVisitNote
                        : words.homeVisitNotOffered,
                    selected: state.mode == 'at_home',
                    onTap: offered
                        ? () => send(const SpaModeSelected('at_home'))
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (state.mode == 'at_home') ...[
          const SizedBox(height: AppSpace.lg),
          LabelledTextField(
            key: const Key('spaBooking_addressField'),
            label: words.homeAddress,
            hint: words.homeAddressHint,
            value: address,
            maxLines: 3,
            maxLength: 200,
            validator: (v) => v.trim().length < kMinHomeAddress
                ? context.l10n.common.tooShort(kMinHomeAddress)
                : null,
            type: TextInputType.streetAddress,
            onChanged: onAddress,
          ),
        ],
        const SizedBox(height: AppSpace.section),
        SectionHeader(title: words.therapistPreference),
        const SizedBox(height: AppSpace.lg),
        Reveal(
          order: 1,
          child: Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final p in const ['any', 'female', 'male'])
                Expanded(
                  child: TherapistPick(
                    key: Key('spaBooking_pref_$p'),
                    label: therapistPrefLabel(words, p),
                    icon: switch (p) {
                      'female' => Icons.woman_rounded,
                      'male' => Icons.man_rounded,
                      _ => Icons.group_rounded,
                    },
                    faces: [
                      for (final t in team)
                        if (p == 'any' || t.gender == p) t,
                    ],
                    selected: state.pref == p,
                    onTap: () => send(SpaPrefSelected(p)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;

  /// Null when the spa doesn't come home.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PickTile(
      single: true,
      textured: true,
      selected: selected,
      onTap: onTap,
      builder: (context, ink) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Icon(icon, size: 32, color: ink.accent),
          ),
          const SizedBox(height: AppSpace.lg),
          Text(title, style: text.titleMedium?.copyWith(color: ink.strong)),
          Text(subtitle, style: text.bodySmall?.copyWith(color: ink.quiet)),
        ],
      ),
    );
  }
}
