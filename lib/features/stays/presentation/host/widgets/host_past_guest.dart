import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/app_avatar.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/presentation/rate/widgets/rate_sheet.dart';
import 'package:rasa/features/reviews/presentation/widgets/review_tile.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/stay_words.dart';
import '../bloc/host_home_bloc.dart';

/// A finished stay: review the guest, see what they said about the home.
class HostPastGuest extends StatelessWidget {
  const HostPastGuest({super.key, required this.booking});

  final HostBooking booking;

  Future<void> _review(BuildContext context) async {
    final words = context.l10n.stays;
    final bloc = context.read<HostHomeBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final b = booking;
    final saved = await RateSheet.show(
      context,
      target: ReviewTarget.guest,
      id: b.id,
      title: words.howWasGuest(b.guestFirstName),
      subtitle: '${b.stayTitle} · ${words.stayRange(b.checkIn, b.checkOut)}',
    );
    if (saved == null) return;
    bloc.add(const HostHomeOpened());
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          saved.publishedAt != null
              ? words.reviewsPublic
              : words.reviewShowsAfterGuest,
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
    final b = booking;
    final mine = b.review.mine;
    final theirs = b.review.theirs;
    return Padding(
      key: Key('host_past_${b.id}'),
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppAvatar(name: b.guestFirstName, url: b.guestPhoto, size: 44),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${b.guestFirstName} · ${b.stayTitle}',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        words.stayRange(b.checkIn, b.checkOut),
                        style: muted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (b.review.canReview) ...[
              const SizedBox(height: AppSpace.md),
              SecondaryButton(
                key: Key('host_review_${b.id}'),
                label: words.reviewGuest(b.guestFirstName),
                height: 48,
                onPressed: () => _review(context),
              ),
            ],
            if (mine != null) ...[
              const SizedBox(height: AppSpace.sm),
              Text(
                mine.publishedAt == null
                    ? words.youRatedHidden(b.guestFirstName, '★' * mine.rating)
                    : words.youRated(b.guestFirstName, '★' * mine.rating),
                style: muted,
              ),
            ],
            if (theirs != null) ...[
              const SizedBox(height: AppSpace.md),
              Text(
                words.guestSaidAboutHome(b.guestFirstName),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpace.sm),
              ReviewTile(review: theirs, target: ReviewTarget.stay),
            ],
          ],
        ),
      ),
    );
  }
}
