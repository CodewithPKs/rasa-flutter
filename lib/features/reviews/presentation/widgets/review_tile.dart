import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/reviews_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/chips/info_chip.dart';
import 'package:rasa/core/widgets/name_plate.dart';
import 'package:rasa/core/widgets/photo_card.dart';

import '../../domain/entities/review_entities.dart';

/// The words for a tag [slug] from [target]'s list (null: any list), in the
/// app language; the slug itself when that list doesn't have it.
String reviewTagWords(
  ReviewsStrings words,
  String slug,
  ReviewTarget? target,
) => isKnownReviewTag(slug, target: target) ? words.tag(slug) : slug;

/// One review: who, when, stars, words, tags, and the spa's reply.
class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.review,
    this.target,
    this.replyLabel,
    this.framed = false,
  });
  final Review review;

  /// On a card of its own, for a list of them.
  final bool framed;

  /// Picks the tag words; null searches every list.
  final ReviewTarget? target;

  /// Over the owner's reply; null reads "Reply from the spa" in the app
  /// language.
  final String? replyLabel;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.reviews;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final when = review.publishedAt ?? review.createdAt;
    final name = review.authorName.isEmpty
        ? words.unnamedAuthor
        : review.authorName;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipOval(
              child: SizedBox.square(
                dimension: 44,
                child: NamePlate(name: name, scale: 0.55),
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleMedium),
                  if (when != null)
                    Text(DateFormat('d MMM yyyy').format(when), style: muted),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Semantics(
              label: words.ratingOutOfFive(review.rating.toDouble()),
              excludeSemantics: true,
              child: PhotoTag(
                label: '${review.rating}',
                icon: Icons.star_rounded,
                hot: true,
              ),
            ),
          ],
        ),
        if (review.comment.isNotEmpty) ...[
          const SizedBox(height: AppSpace.md),
          Text(review.comment, style: theme.textTheme.bodyLarge),
        ],
        if (review.tags.isNotEmpty) ...[
          const SizedBox(height: AppSpace.md),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in review.tags)
                InfoChip(
                  label: reviewTagWords(words, t, target),
                  tone: InfoChipTone.accent,
                ),
            ],
          ),
        ],
        if (review.ownerReply.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpace.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: AppRadius.mdAll,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FireTile(icon: Icons.reply_rounded, size: 30),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        replyLabel ?? words.replyFromSpa,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(review.ownerReply, style: muted),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
    return framed
        ? AppCard(padding: const EdgeInsets.all(AppSpace.lg), child: body)
        : body;
  }
}
