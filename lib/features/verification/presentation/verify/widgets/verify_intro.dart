import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';

import '../../widgets/viewfinder.dart';

/// How the selfie check works: a face in the camera's frame, then four short
/// steps down one line.
class VerifyIntro extends StatelessWidget {
  const VerifyIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final art = tones.art;
    final words = context.l10n.verification;
    final steps = words.introSteps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Reveal(
          child: WinePanel.rings(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    words.introTitle,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: art.champagne,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                ExcludeSemantics(
                  child: Viewfinder(
                    inset: 12,
                    child: CircleAvatar(
                      radius: 34,
                      backgroundColor: art.champagne,
                      child: Icon(
                        Icons.face_retouching_natural_rounded,
                        size: 42,
                        color: art.wine,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Reveal(
          order: 1,
          child: AppCard(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Column(
              children: [
                for (final (i, line) in steps.indexed)
                  _Step(number: i + 1, text: line, last: i == steps.length - 1),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text, required this.last});
  final int number;
  final String text;

  /// No line leads on from it.
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: tones.art.fire,
                ),
                child: Text(
                  '$number',
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 5, bottom: last ? 0 : AppSpace.lg),
              child: Text(text, style: theme.textTheme.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}
