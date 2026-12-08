import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../theme/app_tokens.dart';
import '../../theme/app_tones.dart';
import '../motion/press_scale.dart';

/// Call-to-action button in the brand style. Full width by
/// default; set [expand] to false to make it only as wide as its label.
///
/// Pass [icon] to show it in an accent-coloured badge at the trailing
/// edge, or [leadingIcon] to show a plain icon before the label. A null
/// [onPressed] disables the button.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leadingIcon,
    this.isLoading = false,
    this.height = 52,
    this.expand = true,
    this.warm = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Plain icon shown before the label.
  final IconData? leadingIcon;
  final bool isLoading;
  final double height;

  /// Whether the button fills the width it is given.
  final bool expand;

  /// Whether the button is the warm (peach) one that confirms a choice in
  /// a sheet, e.g. "Apply", instead of the brand colour.
  final bool warm;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final enabled = onPressed != null && !isLoading;
    final fill = warm ? colors.tertiaryContainer : colors.primary;
    // A button that cannot be used yet is grey, not a paler brand colour.
    final disabled = onPressed == null && !isLoading;
    final foreground = disabled
        ? colors.onSurfaceVariant
        : warm
        ? colors.onTertiaryContainer
        : colors.onPrimary;
    final background = disabled ? colors.surfaceContainerHighest : fill;

    final Widget text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(color: foreground),
    );
    final Widget content = Padding(
      // A full-width button keeps its label clear of the trailing badge.
      padding: EdgeInsets.symmetric(
        horizontal: expand ? (icon == null ? AppSpace.lg : height) : 24,
      ),
      child: leadingIcon == null
          ? text
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(leadingIcon, size: 20, color: foreground),
                const SizedBox(width: 8),
                Flexible(child: text),
              ],
            ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        enabled: enabled,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            shadows: disabled || warm ? null : AppTones.of(context).glow,
          ),
          child: Material(
            color: background,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled ? onPressed : null,
              child: Ink(
                height: height,
                width: expand ? double.infinity : null,
                decoration: disabled || warm
                    ? null
                    : BoxDecoration(gradient: AppTones.of(context).art.fire),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (isLoading)
                      LoadingAnimationWidget.staggeredDotsWave(
                        color: foreground,
                        size: 28,
                      ),
                    if (!isLoading)
                      content
                    // A content-width button keeps its width while loading.
                    else if (!expand)
                      Visibility.maintain(visible: false, child: content),
                    if (icon != null && !isLoading)
                      Positioned(
                        right: 6,
                        child: Container(
                          width: height - 12,
                          height: height - 12,
                          decoration: BoxDecoration(
                            color: colors.secondaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            icon,
                            size: 20,
                            color: colors.onSecondaryContainer,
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
