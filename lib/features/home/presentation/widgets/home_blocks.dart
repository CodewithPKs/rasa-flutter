import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/heat_banner.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/features/profile/presentation/bloc/my_profile_bloc.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/presentation/utils/open_place.dart';
import 'package:rasa/features/saved/presentation/widgets/place_row.dart';

/// How far the profile is, as a card with a ring. Hidden once it is complete.
class ProfileNudge extends StatelessWidget {
  const ProfileNudge({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<MyProfileBloc>().state;
    if (s.status != MyProfileStatus.ready || s.profile.isComplete) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final words = context.l10n.home;
    final done = s.profile.completion;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.lg),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpace.md),
        onTap: onTap,
        child: Row(
          key: const Key('home_profileNudge'),
          children: [
            HeatRing(
              value: done / 100,
              size: 64,
              stroke: 5,
              child: Center(
                child: Text(
                  '$done%',
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.labelLarge,
                ),
              ),
            ),
            const SizedBox(width: AppSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(words.nudgeTitle, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    words.nudgeBody,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Icon(
              Icons.arrow_forward_rounded,
              size: 20,
              color: AppTones.of(context).accentText,
            ),
          ],
        ),
      ),
    );
  }
}

/// ₹9 organiser pass: anyone can host.
class HostBanner extends StatelessWidget {
  const HostBanner({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.home;
    return HeatBanner(
      tapKey: const Key('home_hostBanner'),
      title: words.hostBannerTitle,
      body: words.hostBannerBody,
      icon: Icons.celebration_rounded,
      onTap: onTap,
    );
  }
}

/// Cards side by side, from the page margin to the edge of the screen.
class Rail extends StatelessWidget {
  const Rail({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpace.md),
          Reveal(order: i, child: children[i]),
        ],
      ],
    ),
  );
}

/// A section that is empty or did not load, in one quiet line.
class RailMessage extends StatelessWidget {
  const RailMessage({
    super.key,
    required this.text,
    this.onRetry,
    this.inset = true,
  });

  final String text;
  final VoidCallback? onRetry;

  /// Whether to add the page margin.
  final bool inset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset ? AppSpace.page : 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(context.l10n.common.retry),
            ),
        ],
      ),
    );
  }
}

/// A small card of something the user opened before.
class RecentPlace extends StatelessWidget {
  const RecentPlace({super.key, required this.place});
  final SavedPlace place;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      height: 164,
      child: PhotoCard(
        tapKey: Key('home_recent_${place.kind.name}_${place.id}'),
        url: place.photo,
        title: place.title,
        placeholderIcon: placeIcon(place.kind),
        onTap: () => openPlace(context, place.kind, place.id),
      ),
    );
  }
}
