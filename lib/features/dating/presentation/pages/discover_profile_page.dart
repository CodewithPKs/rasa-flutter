import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/name_plate.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/features/profile/presentation/builder/builder_catalogue.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../../domain/entities/dating_entities.dart';
import '../widgets/discover_card.dart';
import '../widgets/swipe_deck.dart';

/// Everything a person shared, laid out like a magazine feature: a cover that
/// fills the top of the screen, then their words on wine and the rest of
/// their photos in turn. Pops with the [SwipeChoice] when one is made here.
class DiscoverProfilePage extends StatelessWidget {
  const DiscoverProfilePage({super.key, required this.profile});

  final DiscoverProfile profile;

  static Future<SwipeChoice?> open(
    BuildContext context,
    DiscoverProfile profile,
  ) => Navigator.of(context).push<SwipeChoice>(
    MaterialPageRoute(builder: (_) => DiscoverProfilePage(profile: profile)),
  );

  @override
  Widget build(BuildContext context) {
    // The website leaves this to the phone app.
    if (context.inBrowser) return const AppOnlyPage(feature: AppOnly.dating);
    final tones = AppTones.of(context);
    final colors = Theme.of(context).colorScheme;
    return SecureScreen(
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  _cover(context),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.page,
                      AppSpace.lg,
                      AppSpace.page,
                      AppSpace.section,
                    ),
                    sliver: SliverList.list(children: _story(context)),
                  ),
                ],
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.md),
                  child: IconButton(
                    key: const Key('discoverProfile_close'),
                    tooltip: context.l10n.common.close,
                    style: IconButton.styleFrom(
                      fixedSize: const Size.square(48),
                      foregroundColor: tones.onPhoto,
                      backgroundColor: tones.photoShade.withValues(alpha: 0.6),
                    ),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg),
              ),
              border: Border.all(color: colors.outlineVariant),
              boxShadow: tones.floating,
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.page,
                  vertical: AppSpace.md,
                ),
                child: _choices(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _choices(BuildContext context) {
    final words = context.l10n.dating;
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: SecondaryButton(
            key: const Key('discoverProfile_pass'),
            label: words.pass,
            onPressed: () => Navigator.of(context).pop(SwipeChoice.pass),
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          flex: 3,
          child: PrimaryButton(
            key: const Key('discoverProfile_like'),
            label: words.like,
            leadingIcon: Icons.favorite_rounded,
            onPressed: () => Navigator.of(context).pop(SwipeChoice.like),
          ),
        ),
      ],
    );
  }

  /// The first photo from edge to edge, drifting slower than the page.
  Widget _cover(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final p = profile;
    final screen = MediaQuery.sizeOf(context);
    final height = p.photosHidden
        ? 320.0
        : (screen.width * 1.3).clamp(0.0, screen.height * 0.68);
    return SliverAppBar(
      automaticallyImplyLeading: false,
      expandedHeight: height,
      toolbarHeight: 0,
      stretch: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: MediaQuery.disableAnimationsOf(context)
            ? CollapseMode.pin
            : CollapseMode.parallax,
        background: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(AppRadius.lg),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(
                url: p.firstPhoto,
                alignment: const Alignment(0, -0.3),
                placeholder: NamePlate(
                  name: p.name,
                  scale: 0.5,
                  alignment: const Alignment(0, -0.3),
                ),
              ),
              const PhotoScrim(top: true, strength: 0.96),
              Positioned(
                left: AppSpace.page,
                right: AppSpace.page,
                bottom: AppSpace.page,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileName(profile: p, color: tones.onPhoto),
                    if (p.job.isNotEmpty)
                      Text(
                        p.job,
                        style: text.titleMedium?.copyWith(
                          color: tones.art.champagne,
                        ),
                      ),
                    if (p.photosHidden) ...[
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        context.l10n.dating.photosAfterMatch(p.name),
                        style: text.bodySmall?.copyWith(color: tones.onPhoto),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _story(BuildContext context) {
    final words = context.l10n.dating;
    final text = Theme.of(context).textTheme;
    final p = profile;
    const gap = SizedBox(height: AppSpace.lg);

    Widget photo(String url, int i) => ClipRRect(
      // The corner that points at the next words is cut tighter.
      borderRadius: BorderRadius.circular(
        AppRadius.lg,
      ).copyWith(bottomRight: const Radius.circular(AppSpace.xs)),
      child: AspectRatio(
        aspectRatio: i.isOdd ? 1 : 4 / 5,
        child: AppNetworkImage(
          url: url,
          placeholderIcon: Icons.person_rounded,
          alignment: const Alignment(0, -0.3),
        ),
      ),
    );

    return [
      if (p.bio.isNotEmpty) ...[
        Reveal(
          order: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(title: words.about),
              const SizedBox(height: AppSpace.sm),
              Text(p.bio, style: text.bodyLarge),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xl),
      ],
      if (p.interests.isNotEmpty) ...[
        Reveal(
          order: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(title: words.interests),
              const SizedBox(height: AppSpace.md),
              Wrap(
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: [
                  for (final (i, t) in p.interests.indexed)
                    _Vibe(label: t, hot: i.isEven),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xl),
      ],
      for (final (i, prompt) in p.prompts.indexed) ...[
        _Quote(
          question: promptLabel(context.l10n.profile, prompt.question),
          answer: prompt.answer,
          hot: i.isOdd,
        ),
        gap,
        if (i + 1 < p.photos.length) ...[photo(p.photos[i + 1], i + 1), gap],
      ],
      for (var i = p.prompts.length + 1; i < p.photos.length; i++) ...[
        photo(p.photos[i], i),
        gap,
      ],
    ];
  }
}

/// One thing they are into, filled.
class _Vibe extends StatelessWidget {
  const _Vibe({required this.label, required this.hot});

  final String label;
  final bool hot;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: AppRadius.fullAll,
        color: hot ? null : tones.art.wine,
        gradient: hot ? tones.art.fire : null,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: hot ? tones.onPhoto : tones.art.champagne,
        ),
      ),
    );
  }
}

/// A question they answered, large, on a filled card.
class _Quote extends StatelessWidget {
  const _Quote({
    required this.question,
    required this.answer,
    required this.hot,
  });

  final String question;
  final String answer;
  final bool hot;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        AppRadius.lg,
      ).copyWith(topLeft: const Radius.circular(AppSpace.xs)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: art.wine,
          gradient: hot ? art.fire : null,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: HeatPattern(
                color: hot
                    ? tones.onPhoto.withValues(alpha: 0.18)
                    : art.pink.withValues(alpha: 0.4),
                focus: const Alignment(0.95, 0.9),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.page,
                AppSpace.page,
                AppSpace.section,
                AppSpace.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    question,
                    style: text.titleSmall?.copyWith(color: tones.onPhoto),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    answer,
                    style: text.headlineLarge?.copyWith(
                      color: hot ? tones.onPhoto : art.champagne,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
