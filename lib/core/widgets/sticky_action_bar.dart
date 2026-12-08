import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_tones.dart';

/// The bar fixed to the bottom of a page with its one main action: usually a
/// price on the left ([title], [caption]) and a `PrimaryButton` as [action].
/// Pads itself above the phone's home indicator.
class StickyActionBar extends StatelessWidget {
  const StickyActionBar({
    super.key,
    required this.action,
    this.title,
    this.caption,
  });

  /// The price or a short fact; without it the action fills the bar.
  final String? title;
  final String? caption;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = this.title;
    final caption = this.caption;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
        boxShadow: AppTones.of(context).floating,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.page,
            vertical: AppSpace.md,
          ),
          child: title == null
              ? action
              : Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          if (caption != null)
                            Text(
                              caption,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.lg),
                    Flexible(flex: 3, child: action),
                  ],
                ),
        ),
      ),
    );
  }
}
