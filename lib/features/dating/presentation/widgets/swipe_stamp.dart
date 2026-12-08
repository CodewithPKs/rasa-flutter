import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// What letting go now would do, as a rubber stamp coming down on the card:
/// faint and large while [strength] is low, pressed on at 1.
class SwipeStamp extends StatelessWidget {
  const SwipeStamp({
    super.key,
    required this.icon,
    required this.label,
    required this.strength,
    required this.alignment,
    required this.angle,
    this.hot = true,
  });

  final IconData icon;
  final String label;
  final double strength;
  final Alignment alignment;
  final double angle;

  /// In fire; false is the cool stamp of a pass.
  final bool hot;

  @override
  Widget build(BuildContext context) {
    final t = strength.clamp(0.0, 1.0);
    if (t < 0.05) return const SizedBox.shrink();
    final tones = AppTones.of(context);
    final art = tones.art;
    final ink = hot ? art.champagne : tones.onPhoto;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The whole photo warms up, or goes dark.
            Opacity(
              opacity: t * (hot ? 0.34 : 0.5),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.lgAll,
                  color: hot ? null : tones.photoShade,
                  gradient: hot ? art.fire : null,
                ),
              ),
            ),
            Align(
              alignment: alignment,
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.xxl),
                child: Transform.rotate(
                  angle: angle,
                  child: Transform.scale(
                    scale: 1.5 - 0.5 * Curves.easeIn.transform(t),
                    child: Opacity(opacity: t, child: _seal(context, ink)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _seal(BuildContext context, Color ink) {
    final tones = AppTones.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: hot ? null : tones.art.night,
          gradient: hot ? tones.art.fire : null,
          borderRadius: AppRadius.mdAll,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md - 4),
            border: Border.all(color: ink, width: 2.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 34, color: ink),
              const SizedBox(width: AppSpace.sm),
              Text(
                label,
                textScaler: TextScaler.noScaling,
                style: Theme.of(
                  context,
                ).textTheme.displayMedium?.copyWith(color: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
