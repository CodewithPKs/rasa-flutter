import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// One plain fact with a line icon: a place, an age range, a house rule.
/// With [onTap] it opens something and ends in a chevron.
class FactRow extends StatelessWidget {
  const FactRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.iconColor,
    this.titleKey,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Key? titleKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final subtitle = this.subtitle;
    final row = Padding(
      padding: EdgeInsets.symmetric(
        vertical: subtitle == null && onTap == null ? AppSpace.sm : AppSpace.md,
      ),
      child: Row(
        crossAxisAlignment: subtitle == null && onTap != null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              icon,
              size: 20,
              color: iconColor ?? colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  key: titleKey,
                  style: subtitle == null && onTap == null
                      ? theme.textTheme.bodyMedium
                      : theme.textTheme.titleSmall,
                ),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: AppSpace.sm),
            Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: colors.onSurfaceVariant,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return MergeSemantics(child: row);
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: row,
          ),
        ),
      ),
    );
  }
}

/// A line of text that leads somewhere, between two hairlines: "Host your
/// own event". Quiet on purpose: it ends a list, it never leads one.
class QuietInvite extends StatelessWidget {
  const QuietInvite({
    super.key,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: colors.outlineVariant),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.page),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          body,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.lg),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: AppTones.of(context).accentText,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
