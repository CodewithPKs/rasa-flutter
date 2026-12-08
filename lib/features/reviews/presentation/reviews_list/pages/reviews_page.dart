import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';

import '../../../domain/entities/review_entities.dart';
import '../../utils/reviews_failure_message.dart';
import '../../widgets/review_summary_card.dart';
import '../../widgets/review_tile.dart';
import '../bloc/reviews_bloc.dart';
import '../widgets/reviews_skeleton.dart';

/// Every review of a spa or home, newest first.
class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key, required this.place, required this.id});
  final ReviewPlace place;
  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ReviewsBloc>()..add(ReviewsRequested(place, id)),
      child: Scaffold(
        body: Column(
          children: [
            PageHeader(
              title: context.l10n.reviews.title,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: BlocBuilder<ReviewsBloc, ReviewsState>(builder: _body),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, ReviewsState s) {
    final bloc = context.read<ReviewsBloc>();
    final words = context.l10n.reviews;
    final failure = s.failure;
    const padding = EdgeInsets.fromLTRB(
      AppSpace.page,
      AppSpace.sm,
      AppSpace.page,
      AppSpace.section,
    );
    switch (s.status) {
      case ReviewsStatus.initial:
      case ReviewsStatus.loading:
        return const SingleChildScrollView(
          padding: padding,
          child: ReviewsSkeleton(count: 4, showBars: true),
        );
      case ReviewsStatus.failure:
        return ReloadWidget(
          errorMessage: failure == null
              ? words.loadFailed
              : reviewsFailureMessage(failure, context.l10n),
          onReload: () => bloc.add(ReviewsRequested(s.place, s.id)),
        );
      case ReviewsStatus.ready:
        if (s.items.isEmpty) {
          return Center(
            child: EmptyState(
              icon: Icons.rate_review_outlined,
              title: words.noneYet,
            ),
          );
        }
        final target = s.place == ReviewPlace.spa
            ? ReviewTarget.spaVisit
            : ReviewTarget.stay;
        return ListView.separated(
          padding: padding,
          // The summary, the reviews, and "show more" while there are more.
          itemCount: 1 + s.items.length + (s.hasMore ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
          itemBuilder: (context, i) {
            if (i == 0) {
              return Reveal(
                child: ReviewSummaryCard(summary: s.summary, target: target),
              );
            }
            if (i > s.items.length) {
              return SecondaryButton(
                key: const Key('reviews_more'),
                label: words.showMore,
                isLoading: s.loadingMore,
                onPressed: s.loadingMore
                    ? null
                    : () => bloc.add(const ReviewsMoreRequested()),
              );
            }
            final review = s.items[i - 1];
            return Reveal(
              key: Key('review_${review.id}'),
              order: i.clamp(0, 4),
              child: ReviewTile(review: review, target: target, framed: true),
            );
          },
        );
    }
  }
}
