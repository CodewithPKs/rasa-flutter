import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';

/// A full-width button in the danger colour, for getting help, reporting and
/// blocking. Its label wraps instead of shortening: in an emergency every
/// word has to be readable, at any text size.
class DangerButton extends StatelessWidget {
  const DangerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.soft = false,
    this.large = false,
    this.isLoading = false,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final IconData? icon;

  /// The quieter, tinted one, next to a solid one.
  final bool soft;

  /// Taller, for the first things to press in an emergency.
  final bool large;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fill = soft ? colors.errorContainer : colors.error;
    final foreground = soft ? colors.onErrorContainer : colors.onError;
    final icon = this.icon;
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: fill,
        foregroundColor: foreground,
        disabledBackgroundColor: fill.withValues(alpha: 0.55),
        disabledForegroundColor: foreground,
        minimumSize: Size.fromHeight(large ? 64 : 56),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md,
        ),
        textStyle: theme.textTheme.titleMedium,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
      child: isLoading
          ? SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: foreground,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 22),
                  const SizedBox(width: AppSpace.sm),
                ],
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
    );
  }
}
