import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

import '../../domain/entities/review_entities.dart';
import 'review_tile.dart';
import 'stars.dart';

/// The big number, stars, count, star bars and what people mention most, on
/// wine.
class ReviewSummaryCard extends StatelessWidget {
  const ReviewSummaryCard({
    super.key,
    required this.summary,
    this.target,
    this.showBars = true,
  });
  final ReviewSummary summary;
  final ReviewTarget? target;
  final bool showBars;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.reviews;
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final champagne = tones.art.champagne;
    final score = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          summary.avg.toStringAsFixed(1),
          style: text.displayLarge?.copyWith(
            fontSize: 60,
            height: 1,
            color: champagne,
            fontFeatures: const [FontFeature.liningFigures()],
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        StarRating(value: summary.avg, size: 18, onWine: true),
        const SizedBox(height: AppSpace.xs),
        Text(
          words.reviewCount(summary.count),
          style: text.labelLarge?.copyWith(color: tones.onPhoto),
        ),
      ],
    );
    final tags = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final t in summary.topTags)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: tones.art.night.withValues(alpha: 0.35),
              borderRadius: AppRadius.fullAll,
              border: Border.all(color: champagne.withValues(alpha: 0.5)),
            ),
            child: Text(
              '${reviewTagWords(words, t.tag, target)} · ${t.count}',
              style: text.labelMedium?.copyWith(color: tones.onPhoto),
            ),
          ),
      ],
    );
    return WinePanel.fans(
      key: const Key('reviews_summary'),
      padding: const EdgeInsets.all(AppSpace.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              score,
              const SizedBox(width: AppSpace.xl),
              if (showBars)
                Expanded(child: _Bars(stars: summary.stars))
              else if (summary.topTags.isNotEmpty)
                Expanded(child: tags)
              else
                const Spacer(),
            ],
          ),
          if (showBars && summary.topTags.isNotEmpty) ...[
            const SizedBox(height: AppSpace.lg),
            tags,
          ],
        ],
      ),
    );
  }
}

/// How many gave each number of stars, 5 first. The bars fill once.
class _Bars extends StatelessWidget {
  const _Bars({required this.stars});

  final List<int> stars;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final most = stars.fold<int>(0, (a, b) => a > b ? a : b);
    return Column(
      children: [
        for (var n = 5; n >= 1; n--)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(16),
                  child: Text(
                    '$n',
                    style: text.labelMedium?.copyWith(
                      color: tones.onPhoto,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Expanded(
                  child: _Bar(value: most == 0 ? 0 : stars[n - 1] / most),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    return ExcludeSemantics(
      child: Container(
        height: 8,
        decoration: BoxDecoration(
          color: art.night.withValues(alpha: 0.45),
          borderRadius: AppRadius.fullAll,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: AppMotion.of(context, const Duration(milliseconds: 900)),
          curve: AppMotion.curve,
          builder: (_, v, child) => FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: v,
            child: child,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [art.pink, art.champagne]),
              borderRadius: AppRadius.fullAll,
            ),
          ),
        ),
      ),
    );
  }
}
