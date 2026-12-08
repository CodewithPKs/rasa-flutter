import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// A tappable line of a safety page, inside an `AppCard` with no padding.
/// Both texts wrap, so nothing that matters is cut off.
class SafetyRow extends StatelessWidget {
  const SafetyRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.hint,
    this.value,
    this.leading,
  });

  final IconData icon;
  final String title;
  final String? hint;

  /// Shown at the end in place of the chevron, e.g. a helpline's number.
  final String? value;

  /// Instead of the icon, e.g. portraits.
  final Widget? leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hint = this.hint;
    final value = this.value;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    leading ?? SafetyIcon(icon: icon),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: theme.textTheme.titleMedium),
                          if (hint != null)
                            Text(
                              hint,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    if (value != null)
                      Text(
                        value,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppTones.of(context).accentText,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      )
                    else
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 22,
                        color: colors.onSurfaceVariant,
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

/// A picture on a wine square; with [on] false a quiet one.
class SafetyIcon extends StatelessWidget {
  const SafetyIcon({super.key, required this.icon, this.on = true});
  final IconData icon;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    final colors = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.change),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: on ? art.wine : colors.surfaceContainerHighest,
        borderRadius: AppRadius.smAll,
      ),
      child: Icon(
        icon,
        size: 21,
        color: on ? art.champagne : colors.onSurfaceVariant,
      ),
    );
  }
}
