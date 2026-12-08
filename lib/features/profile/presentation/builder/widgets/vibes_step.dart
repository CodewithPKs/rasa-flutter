import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

import '../../../domain/entities/my_profile.dart';
import '../bloc/profile_builder_bloc.dart';
import '../builder_catalogue.dart';
import '../utils/vibe_icon.dart';
import 'builder_chip.dart';
import 'builder_step.dart';

/// Step 4: your interests.
class VibesStep extends StatelessWidget {
  const VibesStep({super.key});

  @override
  Widget build(BuildContext context) {
    final picked = context.select(
      (ProfileBuilderBloc b) => b.state.draft.interests,
    );
    final bloc = context.read<ProfileBuilderBloc>();
    final words = context.l10n.profile;
    return BuilderStep(
      title: words.vibesTitle,
      hint: words.vibesHint(MyProfile.minInterests),
      children: [
        _Meter(picked: picked.length),
        const SizedBox(height: AppSpace.lg),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            for (final v in kVibes)
              BuilderChip(
                label: v,
                icon: vibeIcon(v),
                selected: picked.contains(v),
                onTap: () => bloc.add(BuilderVibeToggled(v)),
              ),
          ],
        ),
      ],
    );
  }
}

/// A heart for every vibe there is room for; they light up as you pick.
class _Meter extends StatelessWidget {
  const _Meter({required this.picked});
  final int picked;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final art = tones.art;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      decoration: BoxDecoration(color: art.wine, borderRadius: AppRadius.mdAll),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.profile.vibesPicked(
                    picked,
                    MyProfile.maxInterests,
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: art.champagne),
                ),
              ),
              if (picked >= MyProfile.minInterests)
                Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  color: art.champagne,
                ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < MyProfile.maxInterests; i++)
                AnimatedScale(
                  scale: i < picked ? 1 : 0.8,
                  duration: AppMotion.of(context, AppMotion.change),
                  curve: AppMotion.curve,
                  child: Icon(
                    i < picked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 22,
                    color: i < picked
                        ? art.pink
                        : tones.onPhoto.withValues(alpha: 0.45),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
