import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';

/// One chat bubble: the person's on the right in marigold, Dost's on the
/// left. [onLongPress] (Dost's bubbles) opens "Report this reply".
class DostBubble extends StatelessWidget {
  const DostBubble({
    super.key,
    required this.text,
    required this.mine,
    this.onLongPress,
  });

  final String text;
  final bool mine;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
          ),
          decoration: BoxDecoration(
            color: mine ? AppColors.accent : AppColors.surface2,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(mine ? 18 : 4),
              bottomRight: Radius.circular(mine ? 4 : 18),
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: mine ? AppColors.accentInk : AppColors.fg,
              fontSize: 15,
              height: 1.35,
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
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Text(
          context.l10n.dost.typing(name),
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 13,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
}
