import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/features/bookings/presentation/pages/my_bookings_page.dart';
import 'package:rasa/features/dating/presentation/pages/chats_page.dart';
import 'package:rasa/features/stays/presentation/host/pages/host_home_page.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trip_detail_page.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';
import 'package:rasa/features/spa/presentation/pages/spa_detail_page.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/entities/app_notification.dart';
import '../bloc/notifications_bloc.dart';
import '../utils/notification_days.dart';
import '../utils/notifications_failure_message.dart';
import '../widgets/notification_row.dart';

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

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<NotificationsBloc>()
      ..add(const NotificationsOpened());
    await bloc.stream.firstWhere(
      (s) => !s.refreshing,
      orElse: () => bloc.state,
    );
  }

  void _open(BuildContext context, AppNotification n) {
    if (!n.read) context.read<NotificationsBloc>().add(NotificationRead(n.id));
    final page = targetFor(n);
    if (page == null) return;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationsBloc, NotificationsState>(
      listenWhen: (a, b) => a.noticeTick != b.noticeTick && b.failure != null,
      listener: (context, s) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(notificationsFailureMessage(s.failure!, context.l10n)),
        ),
      ),
      child: Scaffold(
        body: Column(
          children: [
            PageHeader(
              title: context.l10n.notifications.title,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _refresh(context),
                child: BlocBuilder<NotificationsBloc, NotificationsState>(
                  builder: _content,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, NotificationsState s) {
    final words = context.l10n.notifications;
    switch (s.status) {
      case NotificationsStatus.initial || NotificationsStatus.loading:
        return const _Loading();
      case NotificationsStatus.failure:
        return ReloadWidget(
          errorMessage: s.failure == null
              ? words.loadFailed
              : notificationsFailureMessage(s.failure!, context.l10n),
          onReload: () => context.read<NotificationsBloc>().add(
            const NotificationsOpened(),
          ),
        );
      case NotificationsStatus.ready:
        break;
    }
    if (s.items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.only(top: 96),
        children: [
          EmptyState(
            icon: Icons.notifications_none_rounded,
            title: words.empty,
            message: words.emptyHint,
          ),
        ],
      );
    }
    final rows = <Widget>[
      if (s.unread > 0) _UnreadBar(unread: s.unread),
      for (final d in notificationDays(s.items)) ...[
        if (d.day != null)
          _DayTitle(title: notificationDayTitle(d.day!, words)),
        for (final (i, n) in d.items.indexed)
          NotificationRow(
            key: Key('notification_${n.id}'),
            notification: n,
            first: i == 0,
            last: i == d.items.length - 1,
            onTap: () => _open(context, n),
          ),
      ],
    ];
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        bottom: AppSpace.xl + MediaQuery.viewPaddingOf(context).bottom,
      ),
      itemCount: rows.length,
      itemBuilder: (_, i) => Reveal(order: i.clamp(0, 4), child: rows[i]),
    );
  }
}

/// How many are unread, on fire, and the way to clear them all.
class _UnreadBar extends StatelessWidget {
  const _UnreadBar({required this.unread});
  final int unread;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final words = context.l10n.notifications;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.xs,
        AppSpace.page,
        AppSpace.sm,
      ),
      child: WinePanel.fans(
        hot: true,
        padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
        // With very large text the button drops to its own line.
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                words.unread(unread),
                style: text.headlineMedium?.copyWith(
                  color: tones.onPhoto,
                  fontFeatures: const [FontFeature.liningFigures()],
                ),
              ),
              TextButton.icon(
                key: const Key('notifications_readAll'),
                style: TextButton.styleFrom(
                  foregroundColor: tones.art.champagne,
                  iconColor: tones.art.champagne,
                ),
                onPressed: () => context.read<NotificationsBloc>().add(
                  const NotificationsAllRead(),
                ),
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: Text(words.markAllRead),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayTitle extends StatelessWidget {
  const _DayTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.page,
      AppSpace.lg,
      AppSpace.page,
      AppSpace.xs,
    ),
    child: Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Skeletonizer(
        effect: ShimmerEffect(
          baseColor: colors.surfaceContainerHigh,
          highlightColor: colors.surfaceContainerHighest,
        ),
        child: ListView(
          padding: const EdgeInsets.only(top: AppSpace.lg),
          children: [
            for (var i = 0; i < 6; i++)
              NotificationRow(
                notification: const AppNotification(
                  id: '',
                  type: '',
                  title: 'xxxxxxxxxxxxxxxxxxxx',
                  body: 'xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx',
                  read: true,
                ),
                onTap: () {},
              ),
          ],
        ),
      ),
    );
  }
}
