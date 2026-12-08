import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/presentation/rate/widgets/rate_sheet.dart';
import 'package:rasa/features/reviews/presentation/widgets/review_tile.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/stay_words.dart';
import '../bloc/trips_bloc.dart';

/// Rate the stay; see my review and what the host said about me.
class TripReviews extends StatelessWidget {
  const TripReviews({super.key, required this.trip});

  final Trip trip;

  Future<void> _rate(BuildContext context, String until) async {
    final words = context.l10n.stays;
    final bloc = context.read<TripsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await RateSheet.show(
      context,
      target: ReviewTarget.stay,
      id: trip.id,
      title: words.howWasPlace(trip.stayTitle),
      subtitle: words.stayRange(trip.checkIn, trip.checkOut),
    );
    if (saved == null) return;
    bloc.add(TripOpened(trip.id, initial: trip));
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          saved.publishedAt != null
              ? words.reviewsPublic
              : words.reviewShowsAfterHost(until),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final r = trip.review;
    final until = r.openUntil == null
        ? ''
        : DateFormat('d MMM').format(r.openUntil!);
    const close = SizedBox(height: AppSpace.sm);
    return Column(
      key: const Key('trip_reviews'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.canReview) ...[
          SectionHeader(title: words.howWasYourStay),
          close,
          Text(words.reviewBy(until), style: muted),
          const SizedBox(height: AppSpace.lg),
          PrimaryButton(
            key: const Key('trip_rate'),
            label: words.rateYourStay,
            onPressed: () => _rate(context, until),
          ),
        ],
        if (r.mine != null) ...[
          SectionHeader(title: words.yourReview),
          close,
          ReviewTile(review: r.mine!, target: ReviewTarget.stay),
          if (r.mine!.publishedAt == null) ...[
            close,
            Text(words.hiddenUntilHost(until), style: muted),
          ],
        ],
        if (r.theirs != null) ...[
          if (r.mine != null || r.canReview)
            const SizedBox(height: AppSpace.xxl),
          SectionHeader(title: words.whatYourHostSaid),
          close,
          ReviewTile(review: r.theirs!, target: ReviewTarget.guest),
        ],
        if (!r.canReview && r.mine == null && r.theirs == null)
          Text(words.reviewWindowClosed, style: muted),
      ],
    );
  }
}
