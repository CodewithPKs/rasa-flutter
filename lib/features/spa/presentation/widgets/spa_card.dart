import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/art/deco_pattern.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/features/saved/presentation/widgets/save_button.dart';

import '../../domain/entities/spa.dart';
import '../utils/spa_format.dart';

String _km(Spa s) =>
    s.distanceKm == null ? '' : ' · ${s.distanceKm!.toStringAsFixed(1)} km';

/// A spa in a horizontal rail: a tall photo with its words on it. Fills the
/// height its parent gives it.
class SpaMiniCard extends StatelessWidget {
  const SpaMiniCard({
    super.key,
    required this.spa,
    this.onTap,
    this.width = 184,
    this.seed = 0,
  });

  final Spa spa;
  final VoidCallback? onTap;
  final double width;

  /// No longer used: the placeholder looks the same for every spa.
  final int seed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: PhotoCard(
      url: spa.firstPhoto,
      title: spa.name,
      caption: '${spa.area}${_km(spa)}',
      placeholder: const _NoPhoto(),
      topLeft: _RatingTag(spa: spa),
      topRight: SaveButton(place: savedSpa(spa)),
      onTap: onTap,
    ),
  );
}

/// A spa in the list: a wide photo with its name, where it is, its rating and
/// what Rasa checked, all on it.
class SpaListCard extends StatelessWidget {
  const SpaListCard({
    super.key,
    required this.spa,
    this.onTap,
    this.aspectRatio = 1.4,
    this.seed = 0,
  });

  final Spa spa;
  final VoidCallback? onTap;

  /// Of the card.
  final double aspectRatio;

  /// No longer used: the placeholder looks the same for every spa.
  final int seed;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.spa;
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: PhotoCard(
        large: true,
        url: spa.firstPhoto,
        title: spa.name,
        caption:
            '${spa.area}${_km(spa)} · ${words.reviewCount(spa.ratingCount)}',
        placeholder: const _NoPhoto(),
        topLeft: _RatingTag(spa: spa),
        topRight: SaveButton(place: savedSpa(spa)),
        onTap: onTap,
        footer: spa.licenceVerified || spa.homeVisitAvailable
            ? Wrap(
                spacing: AppSpace.lg,
                runSpacing: AppSpace.xs,
                children: [
                  // Only once a person at Rasa checked the licence document.
                  if (spa.licenceVerified)
                    _Fact(
                      icon: Icons.verified_user_outlined,
                      label: words.licensed,
                    ),
                  if (spa.homeVisitAvailable)
                    _Fact(icon: Icons.home_outlined, label: words.homeVisit),
                ],
              )
            : null,
      ),
    );
  }
}

class _RatingTag extends StatelessWidget {
  const _RatingTag({required this.spa});

  final Spa spa;

  @override
  Widget build(BuildContext context) => spa.ratingAvg <= 0
      ? PhotoTag(label: context.l10n.spa.ratingNew, hot: true)
      : PhotoTag(
          label: spa.ratingAvg.toStringAsFixed(1),
          icon: Icons.star_rounded,
        );
}

/// In place of a spa's missing photo. The lotus stands above the name.
class _NoPhoto extends StatelessWidget {
  const _NoPhoto();

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    return ColoredBox(
      color: art.wine,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoPattern(color: art.champagne.withValues(alpha: 0.16)),
          Align(
            alignment: const Alignment(0, -0.62),
            child: Icon(Icons.spa_rounded, size: 44, color: art.champagne),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = AppTones.of(context).art.champagne;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: tint),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: tint),
          ),
        ),
      ],
    );
  }
}
