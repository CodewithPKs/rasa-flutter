import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/presentation/reviews_list/widgets/reviews_section.dart';

import '../../domain/entities/spa.dart';
import '../../domain/entities/spa_detail.dart';
import '../../domain/utils/spa_info.dart';
import 'rich/service_icons.dart';
import 'spa_info_card.dart';
import 'spa_service_row.dart';
import 'therapist_card.dart';

/// Everything under the spa page's photos, in reading order.
class SpaDetailBody extends StatelessWidget {
  const SpaDetailBody({
    super.key,
    required this.detail,
    required this.onService,
    required this.onDirections,
    this.loading = false,
  });

  final SpaDetail detail;

  /// The service at this place in the menu was tapped.
  final ValueChanged<int> onService;
  final ValueChanged<String> onDirections;

  /// Whether [detail] is only a placeholder; then reviews are not loaded.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.spa;
    final text = Theme.of(context).textTheme;
    final spa = detail.spa;
    final about = spa.description.trim();
    final services = detail.services;
    final extras = [
      if (spa.homeVisitAvailable) (Icons.home_rounded, words.homeVisits),
      if (spa.coupleFriendly) (Icons.group_rounded, words.coupleRoom),
      for (final a in spa.amenities) (amenityIcon(a), a),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.lg,
        AppSpace.page,
        AppSpace.section,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(
            child: IntrinsicHeight(
              child: Row(
                spacing: AppSpace.md,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 4, child: _Rating(spa: spa)),
                  Expanded(flex: 5, child: _Licence(spa: spa)),
                ],
              ),
            ),
          ),
          if (about.isNotEmpty)
            _Section(
              title: words.about,
              gap: AppSpace.sm,
              child: Text(
                about,
                key: const Key('spaDetail_about'),
                style: text.bodyLarge,
              ),
            ),
          if (detail.therapists.isNotEmpty)
            _Section(
              title: words.meetTheTeam,
              child: SingleChildScrollView(
                key: const Key('spaDetail_team'),
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 14,
                  children: [
                    for (final (i, t) in detail.therapists.indexed)
                      Reveal(
                        order: 2 + i,
                        child: TherapistCard(
                          therapist: t,
                          onBook: services.isEmpty ? null : () => onService(0),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          _Section(
            title: words.services,
            child: services.isEmpty
                ? Text(words.noServices, style: text.bodyMedium)
                : Column(
                    spacing: AppSpace.md,
                    children: [
                      for (var i = 0; i < services.length; i++)
                        SpaServiceRow(
                          key: Key('spaDetail_service_$i'),
                          service: services[i],
                          onTap: () => onService(i),
                        ),
                    ],
                  ),
          ),
          if (extras.isNotEmpty)
            _Section(title: words.whatYouGet, child: _Extras(extras)),
          if (!loading)
            _Section(
              title: words.reviews,
              child: ReviewsSection(place: ReviewPlace.spa, id: spa.id),
            ),
          if (spa.workingHours.isNotEmpty || fullAddress(spa).isNotEmpty)
            _Section(
              title: words.whenAndWhere,
              child: SpaInfoCard(
                spa: spa,
                now: DateTime.now(),
                onDirections: onDirections,
              ),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.gap = AppSpace.lg,
  });

  final String title;
  final Widget child;
  final double gap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.section),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title),
        SizedBox(height: gap),
        child,
      ],
    ),
  );
}

/// The score, large, or "New" while nobody has rated the spa.
class _Rating extends StatelessWidget {
  const _Rating({required this.spa});

  final Spa spa;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final words = context.l10n.spa;
    final rated = spa.ratingAvg > 0;
    return WinePanel.fans(
      hot: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Text(
                  rated ? spa.ratingAvg.toStringAsFixed(1) : words.ratingNew,
                  style: text.displayMedium?.copyWith(
                    color: tones.onPhoto,
                    height: 1.1,
                    fontFeatures: const [FontFeature.liningFigures()],
                  ),
                ),
                const SizedBox(width: AppSpace.xs),
                Icon(Icons.star_rounded, size: 28, color: tones.art.champagne),
              ],
            ),
          ),
          Text(
            words.reviewCount(spa.ratingCount),
            style: text.labelLarge?.copyWith(color: tones.onPhoto),
          ),
        ],
      ),
    );
  }
}

/// The trade licence number, and whether a person at Rasa checked it.
class _Licence extends StatelessWidget {
  const _Licence({required this.spa});

  final Spa spa;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final words = context.l10n.spa;
    final checked = spa.licenceVerified;
    return WinePanel.fans(
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            checked ? Icons.verified_rounded : Icons.badge_outlined,
            size: 26,
            color: tones.art.champagne,
          ),
          const SizedBox(height: 6),
          if (checked)
            Text(
              words.licenceChecked,
              key: const Key('spa_licensedBadge'),
              style: text.titleSmall?.copyWith(color: tones.onPhoto),
            ),
          Text(
            words.tradeLicence(spa.licenceNo),
            style: text.labelMedium?.copyWith(color: tones.art.champagne),
          ),
        ],
      ),
    );
  }
}

/// What the spa offers, as pills with an icon.
class _Extras extends StatelessWidget {
  const _Extras(this.items);

  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final (icon, label) in items)
          Container(
            padding: const EdgeInsets.fromLTRB(5, 5, 16, 5),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: AppRadius.fullAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FireTile(icon: icon, size: 32, round: true),
                const SizedBox(width: 10),
                Flexible(child: Text(label, style: theme.textTheme.labelLarge)),
              ],
            ),
          ),
      ],
    );
  }
}
