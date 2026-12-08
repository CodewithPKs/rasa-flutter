import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';

import '../bloc/notifications_bloc.dart';
import '../pages/notifications_page.dart';

/// The bell with the unread count. Owns a small bloc for the badge and
/// refreshes it whenever the inbox closes.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, this.style});

  /// How the round button looks; null is a bare icon.
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocProvider(
      create: (_) =>
          sl<NotificationsBloc>()..add(const NotificationsBadgeRequested()),
      child: BlocBuilder<NotificationsBloc, NotificationsState>(
        buildWhen: (a, b) => a.unread != b.unread,
        builder: (context, s) => IconButton(
          key: const Key('home_bell'),
          style: style,
          tooltip: context.l10n.notifications.bell(s.unread),
          onPressed: () async {
            final bloc = context.read<NotificationsBloc>();
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationsPage(),
              ),
            );
            if (!bloc.isClosed) bloc.add(const NotificationsBadgeRequested());
          },
          icon: Badge(
            isLabelVisible: s.unread > 0,
            backgroundColor: theme.colorScheme.primary,
            textColor: theme.colorScheme.onPrimary,
            textStyle: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            // The tooltip already says how many.
            label: ExcludeSemantics(
              child: Text(
                s.unread > 9 ? '9+' : '${s.unread}',
                textScaler: TextScaler.noScaling,
              ),
            ),
            child: const Icon(Icons.notifications_none_rounded),
          ),
        ),
      ),
    );
  }
}
