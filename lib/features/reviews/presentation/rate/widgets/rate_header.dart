import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/art/deco_pattern.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

import '../../widgets/stars.dart';

/// The top of the rating sheet: the question and the stars on wine that warms
/// up into fire with every star.
class RateHeader extends StatelessWidget {
  const RateHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.rating,
    required this.onRated,
  });

  final String title;
  final String subtitle;

  /// 0 before the first tap.
  final int rating;
  final ValueChanged<int> onRated;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    return ColoredBox(
      color: art.wine,
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: rating / 5,
              duration: AppMotion.of(context, AppMotion.page),
              curve: AppMotion.curve,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: art.fire),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoPattern(color: art.champagne.withValues(alpha: 0.12)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              AppSpace.md,
              AppSpace.page,
              AppSpace.page,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tones.onPhoto.withValues(alpha: 0.6),
                      borderRadius: AppRadius.fullAll,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.page),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: text.headlineLarge?.copyWith(color: tones.onPhoto),
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: art.champagne),
                  ),
                ],
                const SizedBox(height: AppSpace.md),
                Center(
                  child: StarPicker(rating: rating, onChanged: onRated),
                ),
                Text(
                  context.l10n.reviews.starMeaning(rating),
                  key: const Key('rate_meaning'),
                  textAlign: TextAlign.center,
                  style: text.titleMedium?.copyWith(color: tones.onPhoto),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
