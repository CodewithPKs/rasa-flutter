import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';

import '../../../domain/entities/review_entities.dart';
import '../../utils/reviews_failure_message.dart';
import '../../widgets/review_tile.dart';
import '../bloc/reviews_bloc.dart';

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
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: Text(
            context.l10n.reviews.title,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: MelaBackground(
          child: BlocBuilder<ReviewsBloc, ReviewsState>(
            builder: (context, s) {
              final bloc = context.read<ReviewsBloc>();
              final words = context.l10n.reviews;
              final failure = s.failure;
              final target = s.place == ReviewPlace.spa
                  ? ReviewTarget.spaVisit
                  : ReviewTarget.stay;
              if (s.status == ReviewsStatus.initial ||
                  s.status == ReviewsStatus.loading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                );
              }
              if (s.status == ReviewsStatus.failure) {
                return ReloadWidget(
                  errorMessage: failure == null
                      ? words.loadFailed
                      : reviewsFailureMessage(failure, context.l10n),
                  onReload: () => bloc.add(ReviewsRequested(s.place, s.id)),
                );
              }
              if (s.items.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(words.noneYet, style: MelaText.muted(context)),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
                children: [
                  ReviewSummaryCard(summary: s.summary, target: target),
                  const SizedBox(height: 12),
                  for (final r in s.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: MelaCard(
                        key: Key('review_${r.id}'),
                        padding: const EdgeInsets.all(14),
                        child: ReviewTile(review: r, target: target),
                      ),
                    ),
                  if (s.hasMore)
                    MelaButton(
                      key: const Key('reviews_more'),
                      label: words.showMore,
                      style: MelaButtonStyle.line,
                      isLoading: s.loadingMore,
                      onPressed: s.loadingMore
                          ? null
                          : () => bloc.add(const ReviewsMoreRequested()),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
