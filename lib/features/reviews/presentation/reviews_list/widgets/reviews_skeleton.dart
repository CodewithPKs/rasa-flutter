import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../domain/entities/review_entities.dart';
import '../../widgets/review_summary_card.dart';
import '../../widgets/review_tile.dart';

/// The shape of a summary and [count] reviews while they load.
class ReviewsSkeleton extends StatelessWidget {
  const ReviewsSkeleton({super.key, this.count = 1, this.showBars = false});

  final int count;
  final bool showBars;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Skeletonizer(
      effect: PulseEffect(
        from: colors.surfaceContainerHigh,
        to: colors.surfaceContainerHighest,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReviewSummaryCard(
            summary: const ReviewSummary(avg: 4.5, count: 10),
            showBars: showBars,
          ),
          for (var i = 0; i < count; i++)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.md),
              child: ReviewTile(
                framed: true,
                review: Review(
                  id: '$i',
                  rating: 5,
                  authorName: 'Reviewer',
                  comment: 'A line or two about how the visit went for them.',
                  createdAt: DateTime(2026),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
