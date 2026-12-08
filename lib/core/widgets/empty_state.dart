import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_tones.dart';
import 'art/heat_art.dart';
import 'art/heat_pattern.dart';
import 'buttons/secondary_button.dart';

/// A pane with nothing to show yet: a mood photo or a small icon, a line that
/// says so, what to do about it, and at most one action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.photoAsset,
    this.art,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.padding = const EdgeInsets.all(AppSpace.xl),
  });

  final String title;
  final String? message;

  /// Shown above the title when there is no [photoAsset].
  final IconData? icon;

  /// A bundled mood photo (`AppAssets`), shown wide above the title.
  final String? photoAsset;

  /// One of Rasa's drawings above the title, for the places about people. Wins
  /// over [photoAsset].
  final HeatScene? art;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final photo = photoAsset;
    final art = this.art;
    final message = this.message;

    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (art != null) ...[
            ClipRRect(
              borderRadius: AppRadius.lgAll,
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: HeatArt(
                  scene: art,
                  focus: const Alignment(0, -0.1),
                  zoom: 0.6,
                ),
              ),
            ),
            const SizedBox(height: AppSpace.xl),
          ] else if (photo != null) ...[
            ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Image.asset(
                  photo,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            const SizedBox(height: AppSpace.xl),
          ] else if (icon != null) ...[
            SizedBox(
              height: 132,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (box) => RadialGradient(
                      colors: [
                        colors.onSurface,
                        colors.onSurface.withValues(alpha: 0),
                      ],
                      stops: const [0.2, 1],
                    ).createShader(box),
                    child: HeatPattern(
                      color: tones.accentText.withValues(alpha: 0.6),
                      focus: Alignment.center,
                      gap: 12,
                    ),
                  ),
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: tones.art.fire,
                      boxShadow: tones.glow,
                    ),
                    child: Icon(icon, size: 28, color: colors.onPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.lg),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpace.xl),
            SecondaryButton(
              key: actionKey,
              label: actionLabel!,
              onPressed: onAction,
              expand: false,
              height: 48,
            ),
          ],
        ],
      ),
    );
  }
}
