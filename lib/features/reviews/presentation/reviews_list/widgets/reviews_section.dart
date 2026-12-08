import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';

import '../../../domain/entities/review_entities.dart';
import '../../widgets/review_summary_card.dart';
import '../../widgets/review_tile.dart';
import '../bloc/reviews_bloc.dart';
import '../pages/reviews_page.dart';
import 'reviews_skeleton.dart';

/// A place's reviews on its detail page: the summary, the latest few and a
/// way to see them all. Every review comes from someone who booked on Rasa.
class ReviewsSection extends StatelessWidget {
  const ReviewsSection({
    super.key,
    required this.place,
    required this.id,
    this.preview = 3,
  });
  final ReviewPlace place;
  final String id;
  final int preview;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ReviewsBloc>()..add(ReviewsRequested(place, id)),
      child: _ReviewsSectionView(preview: preview),
    );
  }
}

class _ReviewsSectionView extends StatelessWidget {
  const _ReviewsSectionView({required this.preview});
  final int preview;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReviewsBloc, ReviewsState>(
      builder: (context, s) {
        final words = context.l10n.reviews;
        final theme = Theme.of(context);
        final muted = theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        );
        switch (s.status) {
          case ReviewsStatus.initial:
          case ReviewsStatus.loading:
            return const ReviewsSkeleton();
          case ReviewsStatus.failure:
            return Row(
              children: [
                Expanded(child: Text(words.loadFailed, style: muted)),
                TextButton(
                  key: const Key('reviews_retry'),
                  onPressed: () => context.read<ReviewsBloc>().add(
                    ReviewsRequested(s.place, s.id),
                  ),
                  child: Text(context.l10n.common.retry),
                ),
              ],
            );
          case ReviewsStatus.ready:
            if (s.summary.count == 0) {
              return Text(
                s.place == ReviewPlace.spa
                    ? words.noneYetSpa
                    : words.noneYetStay,
                key: const Key('reviews_empty'),
                style: muted,
              );
            }
            return _reviews(context, s);
        }
      },
    );
  }

  Widget _reviews(BuildContext context, ReviewsState s) {
    final target = s.place == ReviewPlace.spa
        ? ReviewTarget.spaVisit
        : ReviewTarget.stay;
    final shown = s.items.take(preview).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReviewSummaryCard(summary: s.summary, target: target, showBars: false),
        for (final review in shown) ...[
          const SizedBox(height: AppSpace.md),
          ReviewTile(review: review, target: target, framed: true),
        ],
        if (s.summary.count > shown.length) ...[
          const SizedBox(height: AppSpace.lg),
          SecondaryButton(
            key: const Key('reviews_seeAll'),
            label: context.l10n.reviews.seeAll(s.summary.count),
            height: 48,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ReviewsPage(place: s.place, id: s.id),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
