import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/chips/info_chip.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';
import 'package:rasa/features/profile/presentation/builder/builder_catalogue.dart';

import '../../domain/entities/dating_entities.dart';

/// One person in the deck: their portrait, name and three things they like.
/// Someone who hides their photos until a match is introduced by their own
/// words instead, on wine.
class DiscoverCard extends StatelessWidget {
  const DiscoverCard({
    super.key,
    required this.profile,
    this.photo = 0,
    this.onOpen,
    this.onMenu,
  });

  /// How far the deck's buttons reach up over the card; its words stay above.
  static const double overlap = 40;

  final DiscoverProfile profile;
  final int photo;

  /// Opens the whole profile; no button without it.
  final VoidCallback? onOpen;

  /// Report or block; no button without it.
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final words = context.l10n.dating;
    final p = profile;
    final hidden = p.photosHidden;
    final ink = tones.onPhoto;
    final onDark = IconButton.styleFrom(
      minimumSize: const Size.square(48),
      foregroundColor: ink,
      backgroundColor: tones.photoShade.withValues(alpha: 0.45),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.lgAll,
        boxShadow: tones.lifted,
      ),
      child: Material(
        color: tones.art.wine,
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (!hidden) ...[
              AnimatedSwitcher(
                duration: AppMotion.of(context, AppMotion.change),
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.expand,
                  children: [...previous, ?current],
                ),
                child: AppNetworkImage(
                  key: ValueKey(photo),
                  url: p.photos[photo.clamp(0, p.photos.length - 1)],
                  placeholderIcon: Icons.person_rounded,
                  alignment: const Alignment(0, -0.3),
                ),
              ),
              const PhotoScrim(top: true, strength: 0.96),
            ] else
              HeatPattern(
                color: tones.art.pink.withValues(alpha: 0.4),
                focus: const Alignment(0.9, 0.1),
                gap: 22,
                lips: 120,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.page,
                AppSpace.md,
                AppSpace.md,
                overlap + AppSpace.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p.photos.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(
                        right: AppSpace.sm,
                        bottom: AppSpace.sm,
                      ),
                      child: _PhotoMarks(count: p.photos.length, open: photo),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: hidden
                            ? _HiddenNote(name: p.name)
                            : const SizedBox.shrink(),
                      ),
                      if (onMenu != null)
                        IconButton(
                          key: const Key('discover_safetyMenu'),
                          tooltip: words.reportOrBlock,
                          style: onDark,
                          icon: const Icon(Icons.more_horiz_rounded),
                          onPressed: onMenu,
                        ),
                    ],
                  ),
                  Expanded(
                    child: hidden
                        ? _OwnWords(profile: p)
                        : const SizedBox.shrink(),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ProfileName(profile: p, color: ink),
                            if (p.job.isNotEmpty)
                              Text(
                                p.job,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: tones.art.champagne,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (onOpen != null)
                        IconButton(
                          key: const Key('discover_openProfile'),
                          tooltip: words.viewProfile(p.name),
                          style: onDark,
                          icon: const Icon(Icons.expand_less_rounded, size: 28),
                          onPressed: onOpen,
                        ),
                    ],
                  ),
                  if (p.interests.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.sm),
                    SizedBox(
                      height: InfoChip.heightFor(context),
                      // One line; a vibe that doesn't fit waits in the profile.
                      child: Wrap(
                        spacing: 6,
                        runSpacing: AppSpace.lg,
                        clipBehavior: Clip.hardEdge,
                        children: [
                          for (final t in p.interests.take(3))
                            InfoChip(label: t, tone: InfoChipTone.dark),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One bar per photo; the open one is long and in fire.
class _PhotoMarks extends StatelessWidget {
  const _PhotoMarks({required this.count, required this.open});

  final int count;
  final int open;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.change),
              curve: AppMotion.curve,
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                borderRadius: AppRadius.fullAll,
                color: i == open
                    ? tones.art.champagne
                    : tones.onPhoto.withValues(alpha: 0.36),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Isha, 24" as loud as it fits, with a tick once a person at Rasa checked
/// their selfie.
class ProfileName extends StatelessWidget {
  const ProfileName({super.key, required this.profile, required this.color});

  final DiscoverProfile profile;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final style = Theme.of(
      context,
    ).textTheme.displayLarge?.copyWith(color: color, fontSize: 50, height: 1.2);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Text(
            '${p.name}${p.age != null ? ', ${p.age}' : ''}',
            maxLines: 1,
            textScaler: MediaQuery.textScalerOf(
              context,
            ).clamp(maxScaleFactor: 1.15),
            style: style,
          ),
          if (p.verified) ...[
            const SizedBox(width: AppSpace.sm),
            Tooltip(
              message: context.l10n.dating.selfieVerified,
              child: Icon(
                Icons.verified_rounded,
                color: AppTones.of(context).art.champagne,
                size: 26,
              ),
            ),
          ],
          const SizedBox(width: AppSpace.sm),
        ],
      ),
    );
  }
}

/// "Isha's photos after a match".
class _HiddenNote extends StatelessWidget {
  const _HiddenNote({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final champagne = AppTones.of(context).art.champagne;
    return Row(
      children: [
        Icon(Icons.visibility_off_outlined, size: 18, color: champagne),
        const SizedBox(width: AppSpace.sm),
        Flexible(
          child: Text(
            context.l10n.dating.photosAfterMatch(name),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: champagne),
          ),
        ),
      ],
    );
  }
}

/// The first thing they wrote about themselves, as a line from a letter.
class _OwnWords extends StatelessWidget {
  const _OwnWords({required this.profile});
  final DiscoverProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final p = profile;
    final prompt = p.prompts.firstOrNull;
    final line = prompt?.answer ?? p.bio;
    if (line.isEmpty) return const SizedBox.shrink();
    return ClipRect(
      child: Align(
        alignment: const Alignment(-1, -0.2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (prompt != null) ...[
              Text(
                promptLabel(context.l10n.profile, prompt.question),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: tones.onPhoto,
                ),
              ),
              const SizedBox(height: AppSpace.xs),
            ],
            Flexible(
              child: Text(
                line,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.displaySmall?.copyWith(
                  color: tones.art.champagne,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
