import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

import '../../widgets/dost_identity.dart';

/// One chat bubble: the person's on the right in wine, Dost's on the left in
/// the soft trusted colour. [onLongPress] (Dost's bubbles) opens "Report this
/// reply".
class DostBubble extends StatelessWidget {
  const DostBubble({
    super.key,
    required this.text,
    required this.mine,
    this.joinsAbove = false,
    this.onLongPress,
  });

  final String text;
  final bool mine;

  /// The bubble above is by the same one, so they sit close together.
  final bool joinsAbove;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    const round = Radius.circular(AppRadius.lg);
    const square = Radius.circular(AppSpace.xs);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          margin: EdgeInsets.only(top: joinsAbove ? 2 : AppSpace.md),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: 10,
          ),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
          ),
          decoration: BoxDecoration(
            color: mine ? tones.art.wine : colors.secondaryContainer,
            border: mine
                ? null
                : Border.all(color: colors.secondary.withValues(alpha: 0.28)),
            borderRadius: BorderRadius.only(
              topLeft: joinsAbove && !mine ? square : round,
              topRight: joinsAbove && mine ? square : round,
              bottomLeft: mine ? round : square,
              bottomRight: mine ? square : round,
            ),
          ),
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: mine ? tones.onPhoto : colors.onSecondaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}

/// "Meera typing…" while Dost writes, and between its bubbles.
class DostTypingBubble extends StatelessWidget {
  const DostTypingBubble({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: Row(
        children: [
          DostMark(initial: name, size: 28),
          const SizedBox(width: AppSpace.sm),
          Flexible(
            child: Text(
              context.l10n.dost.typing(name),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
