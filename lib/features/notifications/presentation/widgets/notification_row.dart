import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';

import '../../domain/entities/app_notification.dart';

/// One notification on the day's thread: an icon bead, then its words and the
/// time. An unread one has a bead of fire and lies on a card; a read one is
/// quiet.
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.notification,
    required this.onTap,
    this.first = true,
    this.last = true,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  /// Of its day: the thread starts or ends here.
  final bool first;
  final bool last;

  static const double _bead = 42;
  static const double _top = 14;

  static IconData _iconFor(String screen) => switch (screen) {
    'trip' || 'host' => Icons.cottage_rounded,
    'chat' => Icons.chat_bubble_rounded,
    'verify' => Icons.verified_user_rounded,
    'booking' => Icons.event_available_rounded,
    'event' => Icons.confirmation_number_rounded,
    'spa' => Icons.spa_rounded,
    _ => Icons.notifications_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final art = AppTones.of(context).art;
    final n = notification;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
      child: Stack(
        children: [
          // The thread, behind the beads.
          if (!(first && last))
            Positioned(
              left: _bead / 2 - 1,
              top: first ? _top + _bead / 2 : 0,
              bottom: last ? null : 0,
              height: last ? _top + _bead / 2 : null,
              width: 2,
              child: ColoredBox(color: art.pink.withValues(alpha: 0.45)),
            ),
          Positioned(
            left: 0,
            top: _top,
            child: n.read
                ? Container(
                    width: _bead,
                    height: _bead,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.surfaceContainerHighest,
                    ),
                    child: Icon(
                      _iconFor(n.screen),
                      size: 20,
                      color: colors.onSurfaceVariant,
                    ),
                  )
                : FireTile(icon: _iconFor(n.screen), size: _bead, round: true),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(_bead + 12, 5, 0, 5),
            child: _words(context),
          ),
        ],
      ),
    );
  }

  Widget _words(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final n = notification;
    final unread = !n.read;
    return PressScale(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.mdAll,
          boxShadow: unread ? tones.lifted : null,
        ),
        child: Material(
          color: unread
              ? colors.surfaceContainerLow
              : colors.surfaceContainerLow.withValues(alpha: 0),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
            side: unread
                ? BorderSide(color: tones.art.pink.withValues(alpha: 0.5))
                : BorderSide.none,
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.fromLTRB(unread ? 14 : 4, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    n.title,
                    style: unread
                        ? theme.textTheme.titleMedium
                        : theme.textTheme.titleSmall,
                  ),
                  if (n.body.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      n.body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (n.createdAt != null) ...[
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      DateFormat('h:mm a').format(n.createdAt!.toLocal()),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: unread
                            ? tones.accentText
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
