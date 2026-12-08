import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/buttons/button_pair.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/photo_card.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stay_words.dart';
import '../bloc/host_home_bloc.dart';

/// One of the host's homes: its photo with its name, its price and whether
/// guests can book it, then what the host can do about it.
class HostListingRow extends StatelessWidget {
  const HostListingRow({
    super.key,
    required this.listing,
    required this.busy,
    required this.onEdit,
  });

  final HostListing listing;
  final bool busy;
  final VoidCallback onEdit;

  static IconData _icon(StayListingStatus s) => switch (s) {
    StayListingStatus.draft => Icons.edit_note_rounded,
    StayListingStatus.live => Icons.bolt_rounded,
    StayListingStatus.flagged => Icons.hourglass_top_rounded,
    StayListingStatus.paused => Icons.pause_rounded,
    StayListingStatus.suspended => Icons.block_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final l = listing;
    final live = l.status == StayListingStatus.live;
    return Padding(
      key: Key('host_listing_${l.id}'),
      padding: const EdgeInsets.only(top: AppSpace.md, bottom: AppSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(168),
            child: PhotoCard(
              url: l.draft.photos.isEmpty ? null : l.draft.photos.first,
              placeholderIcon: Icons.cottage_outlined,
              title: l.draft.title.isEmpty ? words.untitled : l.draft.title,
              caption: [
                words.pricePerNight(inr(l.draft.pricePerNightMinor)),
                words.bookingCount(l.bookingCount),
              ].join(' · '),
              topLeft: PhotoTag(
                label: words.listingStatus(l.status),
                icon: _icon(l.status),
                hot: live,
              ),
            ),
          ),
          if (l.moderationNote.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            Text(
              l.moderationNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTones.of(context).warning,
              ),
            ),
          ],
          const SizedBox(height: AppSpace.md),
          ButtonPair(
            minWidth: 130,
            children: [
              SecondaryButton(
                key: Key('host_edit_${l.id}'),
                label: words.edit,
                height: 48,
                onPressed: onEdit,
              ),
              if (l.status == StayListingStatus.draft)
                SecondaryButton(
                  key: Key('host_publish_${l.id}'),
                  label: words.publish,
                  height: 48,
                  isLoading: busy,
                  onPressed: onEdit,
                ),
              if (live || l.status == StayListingStatus.paused)
                SecondaryButton(
                  key: Key('host_pause_${l.id}'),
                  label: live ? words.pause : words.resume,
                  height: 48,
                  isLoading: busy,
                  onPressed: () => context.read<HostHomeBloc>().add(
                    HostListingPauseToggled(l.id, paused: live),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
