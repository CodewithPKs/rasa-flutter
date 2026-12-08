import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/art/deco_pattern.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';

/// The colours of what is written on a [PickTile].
typedef PickInk = ({Color strong, Color quiet, Color accent});

/// Something to pick. Picked, it fills with fire and its words turn white;
/// with no [onTap] it can't be picked and lies flat.
class PickTile extends StatelessWidget {
  const PickTile({
    super.key,
    required this.selected,
    required this.onTap,
    required this.builder,
    this.padding = const EdgeInsets.all(14),
    this.radius = AppRadius.mdAll,
    this.single = false,
    this.textured = false,
  });

  final bool selected;
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, PickInk ink) builder;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;

  /// Exactly one of its group is picked, as with radio buttons.
  final bool single;

  /// Fans on the fire, for a large tile.
  final bool textured;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);
    final onTap = this.onTap;
    final enabled = onTap != null;
    final quick = AppMotion.of(context, AppMotion.change);
    final PickInk ink = selected
        ? (
            strong: tones.onPhoto,
            quiet: tones.onPhoto.withValues(alpha: 0.9),
            accent: tones.art.champagne,
          )
        : (
            strong: enabled ? colors.onSurface : colors.onSurfaceVariant,
            quiet: colors.onSurfaceVariant,
            accent: enabled ? tones.accentText : colors.onSurfaceVariant,
          );
    return PressScale(
      enabled: enabled,
      child: Semantics(
        button: true,
        enabled: enabled,
        inMutuallyExclusiveGroup: single ? true : null,
        checked: single ? selected : null,
        selected: single ? null : selected,
        child: AnimatedContainer(
          duration: quick,
          curve: AppMotion.curve,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: selected
                ? tones.glow
                : enabled
                ? tones.lifted
                : null,
          ),
          child: Material(
            color: enabled
                ? colors.surfaceContainerLow
                : colors.surfaceContainerHigh.withValues(alpha: 0.5),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: enabled && !selected
                  ? BorderSide(color: colors.outlineVariant)
                  : BorderSide.none,
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedOpacity(
                    opacity: selected ? 1 : 0,
                    duration: quick,
                    curve: AppMotion.curve,
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: tones.art.fire),
                      child: textured
                          ? DecoPattern(
                              color: tones.onPhoto.withValues(alpha: 0.14),
                            )
                          : null,
                    ),
                  ),
                ),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: enabled
                        ? () {
                            HapticFeedback.selectionClick();
                            onTap();
                          }
                        : null,
                    child: Padding(
                      padding: padding,
                      child: builder(context, ink),
                    ),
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

/// A [PickTile] as a pill with a label: a filter, a tag.
class PickPill extends StatelessWidget {
  const PickPill({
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
  Widget build(BuildContext context) => PickTile(
    selected: selected,
    onTap: onTap,
    radius: AppRadius.fullAll,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    builder: (context, ink) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: ink.accent),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: ink.strong),
          ),
        ),
      ],
    ),
  );
}
