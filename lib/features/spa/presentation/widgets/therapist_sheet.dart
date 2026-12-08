import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';

import '../../domain/entities/spa_detail.dart';
import 'therapist_portrait.dart';

/// Everything the spa says about one therapist: a tall portrait, then their
/// experience, languages and skills as tiles, and the way to book.
class TherapistSheet extends StatelessWidget {
  const TherapistSheet({super.key, required this.therapist, this.onBook});

  final Therapist therapist;

  /// No button without it.
  final VoidCallback? onBook;

  static Future<void> show(
    BuildContext context,
    Therapist therapist, {
    VoidCallback? onBook,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    clipBehavior: Clip.antiAlias,
    builder: (_) => TherapistSheet(therapist: therapist, onBook: onBook),
  );

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.spa;
    final t = therapist;
    final book = onBook;
    final facts = [
      if (t.experienceYears > 0)
        _Experience(years: words.yearsShort(t.experienceYears)),
      if (t.languages.isNotEmpty) _Languages(languages: t.languages),
    ];

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(therapist: t),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.page,
                      AppSpace.lg,
                      AppSpace.page,
                      AppSpace.lg,
                    ),
                    child: Column(
                      spacing: AppSpace.md,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (facts.isNotEmpty)
                          Reveal(
                            order: 1,
                            child: IntrinsicHeight(
                              child: Row(
                                spacing: AppSpace.md,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final f in facts) Expanded(child: f),
                                ],
                              ),
                            ),
                          ),
                        if (t.specialities.isNotEmpty)
                          Reveal(
                            order: 2,
                            child: _Skills(skills: t.specialities),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (book != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.page,
                AppSpace.xs,
                AppSpace.page,
                AppSpace.lg,
              ),
              child: PrimaryButton(
                key: const Key('therapist_book'),
                label: words.book,
                leadingIcon: Icons.event_available_rounded,
                height: 56,
                onPressed: () {
                  Navigator.of(context).pop();
                  book();
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.therapist});

  final Therapist therapist;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final gender = therapistGender(context.l10n.spa, therapist.gender);
    return AspectRatio(
      aspectRatio: 1.02,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TherapistPortrait(
            therapist: therapist,
            letter: 168,
            letterAt: const Alignment(0, -0.35),
          ),
          const PhotoScrim(strength: 0.92),
          Positioned(
            top: AppSpace.md,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: tones.onPhoto.withValues(alpha: 0.6),
                  borderRadius: AppRadius.fullAll,
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpace.page,
            right: AppSpace.page,
            bottom: AppSpace.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 44, height: 2, color: tones.art.champagne),
                const SizedBox(height: AppSpace.sm),
                Text(
                  therapist.name.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.displayLarge?.copyWith(color: tones.onPhoto),
                ),
                if (gender != null)
                  Text(
                    '${context.l10n.spa.therapist} · $gender',
                    style: text.titleMedium?.copyWith(
                      color: tones.art.champagne,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Experience extends StatelessWidget {
  const _Experience({required this.years});

  final String years;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    return WinePanel.fans(
      hot: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.workspace_premium_rounded, color: tones.art.champagne),
          const SizedBox(height: AppSpace.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              years,
              style: text.displaySmall?.copyWith(
                color: tones.onPhoto,
                fontFeatures: const [FontFeature.liningFigures()],
              ),
            ),
          ),
          Text(
            context.l10n.spa.experience,
            style: text.labelLarge?.copyWith(color: tones.onPhoto),
          ),
        ],
      ),
    );
  }
}

class _Languages extends StatelessWidget {
  const _Languages({required this.languages});

  final List<String> languages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = context.l10n.spa;
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FireTile(icon: Icons.translate_rounded, size: 32),
          const SizedBox(height: AppSpace.sm),
          Text(words.languages, style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            words.speaks(languages.join(', ')),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Skills extends StatelessWidget {
  const _Skills({required this.skills});

  final List<String> skills;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final champagne = tones.art.champagne;
    return WinePanel.fans(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.spa.skills,
            style: text.headlineSmall?.copyWith(color: champagne),
          ),
          const SizedBox(height: AppSpace.md),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final skill in skills)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: tones.art.night.withValues(alpha: 0.35),
                    borderRadius: AppRadius.fullAll,
                    border: Border.all(color: champagne.withValues(alpha: 0.5)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      skill,
                      style: text.labelLarge?.copyWith(color: tones.onPhoto),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
