import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// One message: mine on the right in the brand's fire, theirs on the left
/// on a raised card. Messages from one person in a row sit close together,
/// their touching corners squared off; the last one points at its writer.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.text,
    required this.mine,
    this.joinsAbove = false,
    this.joinsBelow = false,
    this.sending = false,
    this.arrives = false,
  });

  static const EdgeInsets listPadding = EdgeInsets.fromLTRB(
    AppSpace.lg,
    AppSpace.md,
    AppSpace.lg,
    AppSpace.md,
  );

  final String text;
  final bool mine;

  /// The message before, or after, is by the same person.
  final bool joinsAbove;
  final bool joinsBelow;

  /// Not confirmed by the server yet: the text is a little fainter.
  final bool sending;

  /// Pops out of its writer's corner when it is first built.
  final bool arrives;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    const round = Radius.circular(22);
    const tight = Radius.circular(6);
    final above = joinsAbove ? tight : round;
    final ink = mine ? colors.onPrimary : colors.onSurface;
    final bubble = Container(
      margin: EdgeInsets.only(top: joinsAbove ? 3 : AppSpace.md),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: 10,
      ),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.78,
      ),
      decoration: BoxDecoration(
        color: mine ? null : colors.surfaceContainerLow,
        gradient: mine ? tones.art.fire : null,
        border: mine ? null : Border.all(color: colors.outlineVariant),
        boxShadow: mine || joinsBelow ? null : tones.lifted,
        borderRadius: BorderRadius.only(
          topLeft: mine ? round : above,
          bottomLeft: mine ? round : tight,
          topRight: mine ? above : round,
          bottomRight: mine ? tight : round,
        ),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: sending ? ink.withValues(alpha: 0.75) : ink,
        ),
      ),
    );
    final side = mine ? Alignment.centerRight : Alignment.centerLeft;
    // The same widgets whether it arrives or not, so the one before the newest
    // isn't built again.
    return Align(
      alignment: side,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: arrives ? 0 : 1, end: 1),
        duration: AppMotion.of(context, AppMotion.page),
        curve: AppMotion.curve,
        builder: (_, t, child) => Transform.scale(
          scale: 0.6 + 0.4 * t,
          alignment: mine ? Alignment.bottomRight : Alignment.bottomLeft,
          child: Opacity(opacity: t, child: child),
        ),
        child: bubble,
      ),
    );
  }
}
