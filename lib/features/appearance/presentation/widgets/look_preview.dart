import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';

import '../../domain/entities/app_appearance.dart';

/// The app in miniature in one of its looks, drawn with that look's own
/// theme. "Same as phone" is both, cut across the middle.
class LookPreview extends StatelessWidget {
  const LookPreview({super.key, required this.look});
  final AppAppearance look;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: switch (look) {
      AppAppearance.dark => _Mini(theme: AppTheme.dark),
      AppAppearance.light => _Mini(theme: AppTheme.light),
      AppAppearance.system => Stack(
        fit: StackFit.expand,
        children: [
          _Mini(theme: AppTheme.dark),
          ClipPath(
            clipper: const _Half(),
            child: _Mini(theme: AppTheme.light),
          ),
        ],
      ),
    },
  );
}

class _Half extends CustomClipper<Path> {
  const _Half();

  @override
  Path getClip(Size size) => Path()
    ..lineTo(size.width, 0)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_Half old) => false;
}

class _Mini extends StatelessWidget {
  const _Mini({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Theme(
    data: theme,
    child: Builder(
      builder: (context) {
        final colors = theme.colorScheme;
        final tones = AppTones.of(context);
        final art = tones.art;

        Widget bar(double width, double height, Color color) => Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: width,
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: AppRadius.fullAll,
              ),
            ),
          ),
        );

        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tones.aura, colors.surface],
              stops: const [0, 0.4],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.sm),
            child: Column(
              children: [
                const SizedBox(height: AppSpace.xs),
                bar(0.7, 8, theme.textTheme.headlineSmall!.color!),
                const SizedBox(height: 6),
                Expanded(
                  child: ClipRRect(
                    borderRadius: AppRadius.smAll,
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: art.fire),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          HeatPattern(
                            color: tones.onPhoto.withValues(alpha: 0.28),
                            focus: Alignment.center,
                            gap: 9,
                            lips: 34,
                          ),
                          Icon(
                            Icons.favorite_rounded,
                            size: 22,
                            color: tones.onPhoto,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: AppRadius.smAll,
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      bar(0.9, 5, colors.onSurface),
                      const SizedBox(height: 4),
                      bar(0.6, 5, colors.onSurfaceVariant),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 14,
                  decoration: BoxDecoration(
                    color: tones.bar,
                    borderRadius: AppRadius.fullAll,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (var i = 0; i < 4; i++)
                        CircleAvatar(
                          radius: 2.5,
                          backgroundColor: i == 0 ? art.pink : art.champagne,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
