import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// One fact on a booking's ticket: an icon, its name in small and the value,
/// which gets all the width there is.
class TicketFact extends StatelessWidget {
  const TicketFact({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.onWine = false,
  });

  final IconData icon;
  final String label;
  final String value;

  /// On a wine panel instead of a card.
  final bool onWine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                icon,
                size: 22,
                color: onWine ? tones.art.champagne : tones.accentText,
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: onWine
                          ? tones.art.champagne
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    value,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: onWine ? tones.onPhoto : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
