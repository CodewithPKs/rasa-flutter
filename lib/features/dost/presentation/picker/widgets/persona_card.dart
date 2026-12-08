import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';

import '../../../domain/entities/dost_entities.dart';
import '../../widgets/dost_identity.dart';

/// How a [PersonaCard] is filled; neighbours differ.
enum PersonaTone { wine, trusted, night }

/// One persona as the first thing they would say to you: a speech bubble with
/// their mark, name and greeting, and their initial large behind it.
class PersonaCard extends StatelessWidget {
  const PersonaCard({
    super.key,
    required this.persona,
    required this.tone,
    required this.onTap,
    this.wide = false,
    this.tailRight = false,
  });

  final DostPersona persona;
  final PersonaTone tone;
  final VoidCallback onTap;

  /// Across the page, mark beside the words.
  final bool wide;

  /// Which lower corner the bubble points from.
  final bool tailRight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    final p = persona;
    final (Color fill, Color title, Color body) = switch (tone) {
      PersonaTone.wine => (art.wine, art.champagne, tones.onPhoto),
      PersonaTone.trusted => (
        colors.secondary,
        colors.onSecondary,
        colors.onSecondary,
      ),
      PersonaTone.night => (tones.bar, art.champagne, tones.onPhoto),
    };
    const round = Radius.circular(AppRadius.lg);
    const point = Radius.circular(AppSpace.xs);
    final mark = DostMark(
      initial: p.name,
      size: 46,
      inverse: tone == PersonaTone.trusted,
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          p.vibe.isEmpty ? p.name : '${p.name} · ${p.vibe}',
          style: theme.textTheme.titleMedium?.copyWith(color: title),
        ),
        if (p.greeting.isNotEmpty) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            p.greeting,
            maxLines: wide ? 4 : 7,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: body),
          ),
        ],
      ],
    );
    return PressScale(
      child: Semantics(
        button: true,
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: round,
              topRight: round,
              bottomLeft: tailRight ? round : point,
              bottomRight: tailRight ? point : round,
            ),
            side: tone == PersonaTone.night
                ? BorderSide(color: art.pink.withValues(alpha: 0.3))
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                Positioned(
                  right: -6,
                  top: -30,
                  child: ExcludeSemantics(
                    child: Text(
                      p.name.characters.firstOrNull?.toUpperCase() ?? '',
                      textScaler: TextScaler.noScaling,
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 120,
                        height: 1.2,
                        color: title.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  child: wide
                      ? Row(
                          children: [
                            mark,
                            const SizedBox(width: 14),
                            Expanded(child: words),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [mark, const SizedBox(height: 10), words],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
