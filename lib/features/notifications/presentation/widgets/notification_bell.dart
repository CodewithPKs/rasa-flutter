import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';

import '../bloc/notifications_bloc.dart';
import '../pages/notifications_page.dart';

/// 🔔 with the unread count. Owns a small bloc for the badge and refreshes it
/// whenever the inbox closes.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<NotificationsBloc>()..add(const NotificationsBadgeRequested()),
      child: BlocBuilder<NotificationsBloc, NotificationsState>(
        buildWhen: (a, b) => a.unread != b.unread,
        builder: (context, s) => GestureDetector(
          key: const Key('home_bell'),
          onTap: () async {
            final bloc = context.read<NotificationsBloc>();
            await Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsPage()),
            );
            bloc.add(const NotificationsBadgeRequested());
          },
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0x14FFFFFF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.fg,
                  size: 22,
                ),
                if (s.unread > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.pink,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        s.unread > 9 ? '9+' : '${s.unread}',
                        style: const TextStyle(
                          color: AppColors.fg,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
