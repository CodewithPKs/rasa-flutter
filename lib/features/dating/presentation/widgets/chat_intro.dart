import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/name_plate.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';

import 'chat_bubble.dart';

/// The top of every chat: their portrait as a snapshot pinned to wine, and
/// the first-meeting safety tip.
class ChatIntro extends StatelessWidget {
  const ChatIntro({super.key, required this.name, this.photo});

  final String name;
  final String? photo;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, AppSpace.xl, 0, AppSpace.sm),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: AppRadius.lgAll,
              child: ColoredBox(
                color: art.wine,
                child: HeatPattern(
                  color: art.pink.withValues(alpha: 0.42),
                  focus: const Alignment(0.95, 0.8),
                ),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 124),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                136,
                AppSpace.lg,
                AppSpace.page,
                AppSpace.lg,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                heightFactor: 1,
                child: Text(
                  context.l10n.dating.firstMeetTip,
                  style: text.titleSmall?.copyWith(color: art.champagne),
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpace.page,
            top: -AppSpace.md,
            bottom: AppSpace.md,
            child: ExcludeSemantics(
              child: Transform.rotate(
                angle: -0.07,
                child: Container(
                  width: 98,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: art.champagne,
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md - 4),
                    child: AppNetworkImage(
                      url: photo,
                      alignment: const Alignment(0, -0.3),
                      placeholder: NamePlate(name: name, scale: 0.6),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 96,
            bottom: 2,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: art.fire,
                border: Border.all(color: art.champagne, width: 2),
              ),
              child: Icon(
                Icons.favorite_rounded,
                size: 17,
                color: art.champagne,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The top of a chat nobody has written in: their portrait, large, the name
/// and the first-meeting safety tip on it.
class ChatCover extends StatelessWidget {
  const ChatCover({
    super.key,
    required this.name,
    required this.height,
    this.photo,
  });

  final String name;
  final String? photo;
  final double height;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    return Reveal(
      child: ClipRRect(
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(
                url: photo,
                alignment: const Alignment(0, -0.3),
                placeholder: NamePlate(
                  name: name,
                  scale: 0.6,
                  alignment: const Alignment(0, -0.5),
                ),
              ),
              const PhotoScrim(strength: 0.96),
              Positioned(
                left: AppSpace.page,
                right: AppSpace.page,
                bottom: AppSpace.lg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The header says it too.
                    ExcludeSemantics(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.displayMedium?.copyWith(
                          color: tones.onPhoto,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      context.l10n.dating.firstMeetTip,
                      style: text.titleSmall?.copyWith(
                        color: tones.art.champagne,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Questions to open with, in a chat nobody has written in, dealt like cards
/// two by two. A tap hands one to [onPick]; nothing is sent.
class ChatStarters extends StatelessWidget {
  const ChatStarters({super.key, required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = context.l10n.dating;
    final starters = words.starters;

    Widget card(int i) => Expanded(
      child: i < starters.length
          ? Reveal(
              order: i + 1,
              child: _StarterCard(
                index: i,
                text: starters[i],
                onTap: () => onPick(starters[i]),
              ),
            )
          : const SizedBox.shrink(),
    );

    return Padding(
      padding: ChatBubble.listPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(words.startersTitle, style: theme.textTheme.headlineSmall),
          for (var i = 0; i < starters.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [card(i), const SizedBox(width: 10), card(i + 1)],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StarterCard extends StatelessWidget {
  const _StarterCard({
    required this.index,
    required this.text,
    required this.onTap,
  });

  final int index;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final art = tones.art;
    // Wine, fire, champagne, night: a hand of four suits.
    final (Color fill, Color ink, bool hot) = switch (index % 4) {
      0 => (art.wine, art.champagne, false),
      1 => (art.red, tones.onPhoto, true),
      2 => (art.champagne, art.wine, false),
      _ => (tones.bar, art.champagne, false),
    };
    return PressScale(
      child: Semantics(
        button: true,
        child: Material(
          color: fill,
          borderRadius: AppRadius.mdAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('chat_starter_$index'),
            onTap: onTap,
            child: Ink(
              decoration: hot ? BoxDecoration(gradient: art.fire) : null,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    switch (index % 4) {
                      0 => Icons.favorite_rounded,
                      1 => Icons.nightlife_rounded,
                      2 => Icons.wine_bar_rounded,
                      _ => Icons.local_fire_department_rounded,
                    },
                    size: 22,
                    color: ink,
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    text,
                    style: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(color: ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
