import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_avatar.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/core/widgets/quiet_rows.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/presentation/reviews_list/widgets/reviews_section.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../widgets/amenity_icon.dart';
import '../../widgets/stay_format.dart';
import '../../widgets/stay_words.dart';

/// The home's name, where it is, its size in figures, who hosts it and their
/// own words.
class StayIntro extends StatelessWidget {
  const StayIntro({super.key, required this.detail});

  final StayDetail detail;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final c = detail.card;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.page,
        AppSpace.page,
        AppSpace.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              c.title,
              style: theme.textTheme.headlineLarge?.copyWith(height: 1.1),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              if (c.ratingCount > 0) ...[
                PhotoTag(
                  label: c.ratingAvg.toStringAsFixed(1),
                  icon: Icons.star_rounded,
                  hot: true,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  words.kindIn(words.kind(c.kind), c.place),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Reveal(
            child: _Size([
              words.guestCount(c.maxGuests),
              words.bedroomCount(c.bedrooms),
              words.bedCount(c.beds),
              words.bathCount(c.bathrooms),
            ]),
          ),
          const SizedBox(height: AppSpace.md),
          Reveal(order: 1, child: HostLine(host: detail.host)),
          if (detail.description.isNotEmpty) ...[
            const SizedBox(height: AppSpace.lg),
            Text(detail.description, style: theme.textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }
}

/// "6 guests", "3 bedrooms"… in a row, the figures large on wine.
class _Size extends StatelessWidget {
  const _Size(this.counts);

  /// Each starts with its number.
  final List<String> counts;

  @override
  Widget build(BuildContext context) => WinePanel(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpace.sm,
      vertical: AppSpace.md,
    ),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
    child: Builder(
      builder: (context) {
        final text = Theme.of(context).textTheme;
        final tones = AppTones.of(context);
        return Row(
          children: [
            for (final count in counts)
              Expanded(
                child: Semantics(
                  label: count,
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      children: [
                        FittedBox(
                          child: Text(
                            count.split(' ').first,
                            style: text.displaySmall?.copyWith(
                              height: 1.1,
                              color: tones.art.champagne,
                              fontFeatures: const [FontFeature.liningFigures()],
                            ),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            count.split(' ').skip(1).join(' '),
                            style: text.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// The host, and whether Rasa has checked who they are.
class HostLine extends StatelessWidget {
  const HostLine({super.key, required this.host});

  final StayHost host;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final verified = host.selfieVerified && host.idVerified;
    final line = [
      if (verified) words.selfieIdVerified,
      if (host.memberSince != null) words.onRasaSince(host.memberSince!),
    ].join(' · ');
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            height: 58,
            child: Stack(
              children: [
                AppAvatar(
                  name: host.firstName,
                  url: host.photo,
                  size: 56,
                  ring: verified,
                ),
                if (verified)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: tones.art.fire,
                        border: Border.all(
                          color: colors.surfaceContainerLow,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: tones.onPhoto,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  words.hostedBy(host.firstName),
                  style: theme.textTheme.headlineSmall,
                ),
                if (line.isNotEmpty)
                  Text(
                    line,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What the home has, its rules, how to cancel and what guests said.
class StayAbout extends StatelessWidget {
  const StayAbout({super.key, required this.detail});

  final StayDetail detail;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final d = detail;
    final rules = d.rules;
    const gap = SizedBox(height: AppSpace.section);
    const close = SizedBox(height: AppSpace.md);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.section,
        AppSpace.page,
        AppSpace.section,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (d.amenities.isNotEmpty) ...[
            SectionHeader(title: words.amenitiesTitle),
            close,
            _Amenities(d.amenities),
            gap,
          ],
          SectionHeader(title: words.houseRules),
          close,
          AppCard(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.sm,
              AppSpace.lg,
              AppSpace.sm,
            ),
            child: Column(
              children: [
                FireFact(
                  icon: Icons.schedule_rounded,
                  title: words.checkInOut(
                    clock12(rules.checkInFrom),
                    clock12(rules.checkOutBy),
                  ),
                ),
                AppCard.divider(context),
                const SizedBox(height: AppSpace.xs),
                _Rules([
                  (
                    rules.coupleFriendly
                        ? Icons.favorite_border_rounded
                        : Icons.info_outline_rounded,
                    rules.coupleFriendly
                        ? words.couplesWelcome
                        : words.askAboutCouples,
                  ),
                  (
                    Icons.badge_outlined,
                    rules.localIdsAccepted
                        ? words.localIdsAccepted
                        : words.localIdsMaybeNot,
                  ),
                  (
                    rules.smokingAllowed
                        ? Icons.smoking_rooms_rounded
                        : Icons.smoke_free_rounded,
                    rules.smokingAllowed
                        ? words.smokingAllowed
                        : words.noSmoking,
                  ),
                  (
                    Icons.pets_outlined,
                    rules.petsAllowed ? words.petsWelcome : words.noPets,
                  ),
                  (Icons.volume_off_outlined, words.noParties),
                  (
                    Icons.bedtime_outlined,
                    d.minNights > 1
                        ? words.minNightsRule(d.minNights)
                        : words.overnightOnly,
                  ),
                ]),
                if (rules.extra.isNotEmpty)
                  FactRow(icon: Icons.notes_rounded, title: rules.extra),
              ],
            ),
          ),
          if (d.cancellationLine.isNotEmpty) ...[
            close,
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.sm,
              ),
              child: FireFact(
                icon: Icons.event_repeat_rounded,
                title: words.cancellationPolicy,
                subtitle: d.cancellationLine,
              ),
            ),
          ],
          gap,
          SectionHeader(title: words.reviews),
          close,
          ReviewsSection(place: ReviewPlace.stay, id: d.card.id),
          gap,
          WinePanel(
            padding: const EdgeInsets.all(AppSpace.lg),
            shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
            child: Builder(
              builder: (context) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.shield_rounded,
                    size: 26,
                    color: AppTones.of(context).art.champagne,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      words.privacyNote,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Short rules in two columns; one when the text is large.
class _Rules extends StatelessWidget {
  const _Rules(this.rules);

  final List<(IconData, String)> rules;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final columns = box.maxWidth / scale < 280 ? 1 : 2;
      return Column(
        children: [
          for (var i = 0; i < rules.length; i += columns)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = i; j < i + columns && j < rules.length; j++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            rules[j].$1,
                            size: 20,
                            color: AppTones.of(context).accentText,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              rules[j].$2,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
        ],
      );
    },
  );
}

/// What the home has, as filled labels that fit as many on a line as they can.
class _Amenities extends StatelessWidget {
  const _Amenities(this.amenities);

  final List<String> amenities;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final a in amenities)
          Container(
            padding: const EdgeInsets.fromLTRB(5, 5, 14, 5),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: AppRadius.fullAll,
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.primaryContainer,
                  ),
                  child: Icon(
                    amenityIcon(StayAmenity.parse(a)),
                    size: 17,
                    color: AppTones.of(context).accentText,
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Flexible(
                  child: Text(
                    words.amenityNamed(a),
                    style: theme.textTheme.labelLarge,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
