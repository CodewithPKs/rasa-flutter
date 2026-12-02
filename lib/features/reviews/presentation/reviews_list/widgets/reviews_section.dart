import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../../domain/entities/review_entities.dart';
import '../../widgets/review_tile.dart';
import '../bloc/reviews_bloc.dart';
import '../pages/reviews_page.dart';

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
        final target = s.place == ReviewPlace.spa
            ? ReviewTarget.spaVisit
            : ReviewTarget.stay;
        switch (s.status) {
          case ReviewsStatus.initial:
          case ReviewsStatus.loading:
            return const SizedBox(
              height: 60,
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accent,
                  ),
                ),
              ),
            );
          case ReviewsStatus.failure:
            return Row(
              children: [
                Expanded(
                  child: Text(
                    'Couldn’t load reviews',
                    style: MelaText.muted(context),
                  ),
                ),
                TextButton(
                  key: const Key('reviews_retry'),
                  onPressed: () => context.read<ReviewsBloc>().add(
                    ReviewsRequested(s.place, s.id),
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(color: AppColors.accent),
                  ),
                ),
              ],
            );
          case ReviewsStatus.ready:
            if (s.summary.count == 0) {
              return MelaCard(
                key: const Key('reviews_empty'),
                padding: const EdgeInsets.all(14),
                child: Text(
                  s.place == ReviewPlace.spa
                      ? 'No reviews yet. Only people who booked here on Rasa '
                            'can review — so every review is a real visit.'
                      : 'No reviews yet. Only guests who stayed here through '
                            'Rasa can review.',
                  style: MelaText.muted(context),
                ),
              );
            }
            final shown = s.items.take(preview).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReviewSummaryCard(
                  summary: s.summary,
                  target: target,
                  showBars: false,
                ),
                const SizedBox(height: 10),
                MelaCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      for (var i = 0; i < shown.length; i++) ...[
                        if (i != 0)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1, color: AppColors.line),
                          ),
                        ReviewTile(review: shown[i], target: target),
                      ],
                    ],
                  ),
                ),
                if (s.summary.count > shown.length)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      key: const Key('reviews_seeAll'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReviewsPage(place: s.place, id: s.id),
                        ),
                      ),
                      child: Text(
                        'See all ${s.summary.count} reviews',
                        style: const TextStyle(color: AppColors.accent),
                      ),
                    ),
                  ),
              ],
            );
        }
      },
    );
  }
}
