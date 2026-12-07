import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/features/bookings/presentation/pages/my_bookings_page.dart';
import 'package:rasa/features/dating/presentation/pages/chats_page.dart';
import 'package:rasa/features/stays/presentation/host/pages/host_home_page.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trip_detail_page.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';
import 'package:rasa/features/spa/presentation/pages/spa_detail_page.dart';

import '../../domain/entities/app_notification.dart';
import '../bloc/notifications_bloc.dart';
import '../utils/notifications_failure_message.dart';

/// The bell's inbox. A tap marks it read and opens what it's about.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotificationsBloc>()..add(const NotificationsOpened()),
      child: const _NotificationsView(),
    );
  }
}

/// Where a notification's tap goes; null = nowhere special.
Widget? targetFor(AppNotification n) {
  switch (n.screen) {
    case 'trip':
      return n.targetId.isEmpty ? null : TripDetailPage(tripId: n.targetId);
    case 'host':
      return const HostHomePage();
    case 'chat':
      return const DatingChatsPage();
    case 'verify':
      return const VerifyPage();
    case 'booking':
    case 'event':
      return const MyBookingsPage();
    case 'spa':
      return n.targetId.isEmpty ? null : SpaDetailPage(spaId: n.targetId);
    default:
      return null;
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.notifications;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.fg),
        title: Text(
          words.title,
          style: const TextStyle(
            color: AppColors.fg,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          BlocSelector<NotificationsBloc, NotificationsState, int>(
            selector: (s) => s.unread,
            builder: (context, unread) => unread == 0
                ? const SizedBox.shrink()
                : TextButton(
                    key: const Key('notifications_readAll'),
                    onPressed: () => context.read<NotificationsBloc>().add(
                      const NotificationsAllRead(),
                    ),
                    child: Text(
                      words.markAllRead,
                      style: const TextStyle(color: AppColors.accent),
                    ),
                  ),
          ),
        ],
      ),
      body: MelaBackground(
        child: BlocBuilder<NotificationsBloc, NotificationsState>(
          builder: (context, s) {
            final bloc = context.read<NotificationsBloc>();
            if (s.status == NotificationsStatus.loading ||
                s.status == NotificationsStatus.initial) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              );
            }
            if (s.status == NotificationsStatus.failure) {
              return ReloadWidget(
                errorMessage: s.failure == null
                    ? words.loadFailed
                    : notificationsFailureMessage(s.failure!, context.l10n),
                onReload: () => bloc.add(const NotificationsOpened()),
              );
            }
            if (s.items.isEmpty) {
              return Center(
                child: Text(words.empty, style: MelaText.muted(context)),
              );
            }
            return RefreshIndicator(
              color: AppColors.accent,
              onRefresh: () async => bloc.add(const NotificationsOpened()),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                itemCount: s.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final n = s.items[i];
                  return MelaCard(
                    key: Key('notification_${n.id}'),
                    padding: const EdgeInsets.all(14),
                    onTap: () {
                      if (!n.read) bloc.add(NotificationRead(n.id));
                      final page = targetFor(n);
                      if (page != null) {
                        Navigator.of(
                          context,
                        ).push(MaterialPageRoute(builder: (_) => page));
                      }
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Icon(
                            Icons.circle,
                            size: 9,
                            color: n.read ? Colors.transparent : AppColors.pink,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                n.title,
                                style: TextStyle(
                                  color: AppColors.fg,
                                  fontWeight: n.read
                                      ? FontWeight.w500
                                      : FontWeight.w800,
                                ),
                              ),
                              if (n.body.isNotEmpty)
                                Text(
                                  n.body,
                                  style: MelaText.muted(context, size: 12),
                                ),
                              if (n.createdAt != null)
                                Text(
                                  DateFormat(
                                    'd MMM, h:mm a',
                                  ).format(n.createdAt!.toLocal()),
                                  style: MelaText.muted(context, size: 11),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
