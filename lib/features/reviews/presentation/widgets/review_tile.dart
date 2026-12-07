import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/reviews_strings.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../domain/entities/review_entities.dart';
import 'stars.dart';

/// The words for a tag [slug] from [target]'s list (null: any list), in the
/// app language; the slug itself when that list doesn't have it.
String reviewTagWords(
  ReviewsStrings words,
  String slug,
  ReviewTarget? target,
) => isKnownReviewTag(slug, target: target) ? words.tag(slug) : slug;

/// One review: who, when, stars, tags, words, and the spa's reply.
class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.review,
    this.target,
    this.replyLabel,
  });
  final Review review;

  /// Picks the tag words; null searches every list.
  final ReviewTarget? target;

  /// Over the owner's reply; null reads "Reply from the spa" in the app
  /// language.
  final String? replyLabel;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.reviews;
    final when = review.publishedAt ?? review.createdAt;
    final name = review.authorName.isEmpty
        ? words.unnamedAuthor
        : review.authorName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            MelaAvatar(
              initial: name[0].toUpperCase(),
              size: 34,
              seed: name.length,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (when != null)
                    Text(
                      DateFormat('d MMM yyyy').format(when),
                      style: MelaText.muted(context, size: 11),
                    ),
                ],
              ),
            ),
            StarRating(value: review.rating.toDouble()),
          ],
        ),
        if (review.tags.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in review.tags)
                MelaPill(
                  label: reviewTagWords(words, t, target),
                  tone: PillTone.leaf,
                ),
            ],
          ),
        ],
        if (review.comment.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            review.comment,
            style: const TextStyle(color: AppColors.fg, height: 1.4),
          ),
        ],
        if (review.ownerReply.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  replyLabel ?? words.replyFromSpa,
                  style: MelaText.muted(context, size: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  review.ownerReply,
                  style: const TextStyle(color: AppColors.fg, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The big number, stars, count, star bars and what people mention most.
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
    final most = summary.stars.fold<int>(0, (a, b) => a > b ? a : b);
    return MelaCard(
      key: const Key('reviews_summary'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Text(
                    summary.avg.toStringAsFixed(1),
                    style: MelaText.h1(context),
                  ),
                  StarRating(value: summary.avg),
                  const SizedBox(height: 2),
                  Text(
                    words.reviewCount(summary.count),
                    style: MelaText.muted(context, size: 11),
                  ),
                ],
              ),
              if (showBars) ...[
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    children: [
                      for (var n = 5; n >= 1; n--)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 14,
                                child: Text(
                                  '$n',
                                  style: MelaText.muted(context, size: 11),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: most == 0
                                        ? 0
                                        : summary.stars[n - 1] / most,
                                    minHeight: 6,
                                    backgroundColor: AppColors.surface2,
                                    color: AppColors.star,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (summary.topTags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in summary.topTags)
                  MelaPill(
                    label:
                        '${reviewTagWords(words, t.tag, target)} · ${t.count}',
                    tone: PillTone.gold,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
