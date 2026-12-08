import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';

/// The next free photo place.
class AddPhotoTile extends StatelessWidget {
  const AddPhotoTile({
    super.key,
    required this.large,
    required this.loading,
    required this.onTap,
  });

  /// The main place: says in words what it is for.
  final bool large;
  final bool loading;

  /// Null while a photo uploads.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final art = tones.art;
    final size = large ? 64.0 : 40.0;
    return PressScale(
      enabled: onTap != null,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: context.l10n.profile.addPhoto,
        child: Material(
          color: art.wine,
          borderRadius: AppRadius.mdAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('builder_addPhoto'),
            onTap: onTap,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: HeatPattern(
                    color: art.pink.withValues(alpha: 0.4),
                    focus: Alignment(0, large ? -0.2 : 0),
                    gap: 14,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: size,
                      height: size,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: art.fire,
                      ),
                      child: loading
                          ? SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: tones.onPhoto,
                              ),
                            )
                          : Icon(
                              Icons.add_a_photo_rounded,
                              size: size * 0.46,
                              color: tones.onPhoto,
                            ),
                    ),
                    if (large) ...[
                      const SizedBox(height: AppSpace.md),
                      ExcludeSemantics(
                        child: Text(
                          context.l10n.profile.addPhoto,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(color: art.champagne),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A place still to come: its number, waiting.
class WaitingPhotoTile extends StatelessWidget {
  const WaitingPhotoTile({super.key, required this.number});
  final int number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExcludeSemantics(
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: AppRadius.mdAll,
        ),
        child: Text(
          '$number',
          textScaler: TextScaler.noScaling,
          style: theme.textTheme.displaySmall?.copyWith(
            color: AppTones.of(context).accentText.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}
