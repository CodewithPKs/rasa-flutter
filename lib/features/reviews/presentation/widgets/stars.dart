import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// Five stars showing a rating (halves allowed).
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.size = 14,
    this.onWine = false,
  });
  final double value;
  final double size;

  /// On a wine panel instead of the page.
  final bool onWine;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final rating = onWine ? tones.art.champagne : tones.rating;
    final empty = onWine
        ? tones.art.champagne.withValues(alpha: 0.5)
        : Theme.of(context).colorScheme.outline;
    return Semantics(
      label: context.l10n.reviews.ratingOutOfFive(value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              value >= i
                  ? Icons.star_rounded
                  : value >= i - 0.5
                  ? Icons.star_half_rounded
                  : Icons.star_outline_rounded,
              size: size,
              color: value >= i - 0.5 ? rating : empty,
            ),
        ],
      ),
    );
  }
}

/// Five tappable stars for writing a review, in champagne on wine. Each grows
/// as it fills, one after the other.
class StarPicker extends StatelessWidget {
  const StarPicker({
    super.key,
    required this.rating,
    required this.onChanged,
    this.size = 44,
  });
  final int rating;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final champagne = AppTones.of(context).art.champagne;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
              key: Key('rate_star_$i'),
              tooltip: context.l10n.common.stars(i),
              isSelected: i <= rating,
              onPressed: () {
                HapticFeedback.selectionClick();
                onChanged(i);
              },
              icon: AnimatedScale(
                scale: i <= rating ? 1 : 0.8,
                duration: AppMotion.of(
                  context,
                  Duration(milliseconds: 140 + 60 * i),
                ),
                curve: AppMotion.curve,
                child: Icon(
                  i <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: size,
                  color: i <= rating
                      ? champagne
                      : champagne.withValues(alpha: 0.6),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
