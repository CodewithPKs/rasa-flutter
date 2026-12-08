import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';

/// A pickable pill, tall enough for a thumb. Fire runs through it from the
/// left when it is picked, and back when it is let go.
class BuilderChip extends StatelessWidget {
  const BuilderChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final icon = this.icon;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: PressScale(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: selected ? 1 : 0),
            duration: AppMotion.of(context, AppMotion.page),
            curve: AppMotion.curve,
            builder: (context, t, _) => Material(
              color: colors.surfaceContainerHigh,
              shape: StadiumBorder(
                side: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: 1 - t),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Stack(
                  children: [
                    if (t > 0)
                      Positioned.fill(
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: t,
                          child: DecoratedBox(
                            decoration: BoxDecoration(gradient: tones.art.fire),
                          ),
                        ),
                      ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: icon == null ? AppSpace.lg : 14,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (icon != null) ...[
                              Icon(
                                icon,
                                size: 18,
                                color: Color.lerp(
                                  tones.accentText,
                                  colors.onPrimary,
                                  t,
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Text(
                                label,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: Color.lerp(
                                    colors.onSurface,
                                    colors.onPrimary,
                                    t,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
