import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';

/// Five stars showing a rating (halves allowed).
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.value, this.size = 14});
  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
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
              color: value >= i - 0.5 ? AppColors.star : AppColors.muted,
            ),
        ],
      ),
    );
  }
}

/// Five tappable stars for writing a review.
class StarPicker extends StatelessWidget {
  const StarPicker({
    super.key,
    required this.rating,
    required this.onChanged,
    this.size = 40,
  });
  final int rating;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            key: Key('rate_star_$i'),
            tooltip: context.l10n.common.stars(i),
            onPressed: () => onChanged(i),
            icon: Icon(
              i <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: i <= rating ? AppColors.star : AppColors.muted,
            ),
          ),
      ],
    );
  }
}
