import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';

import '../../../domain/entities/app_notification.dart';
import '../../pages/notifications_page.dart';
import '../bloc/push_bloc.dart';

/// Around the signed-in app: a tapped notification opens what it's about, one
/// that arrives while the app is open shows at the bottom.
class PushListener extends StatelessWidget {
  const PushListener({super.key, required this.child});

  final Widget child;

  static void _open(NavigatorState navigator, AppNotification n) =>
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => targetFor(n) ?? const NotificationsPage(),
        ),
      );

  static void _onMessage(BuildContext context, PushState state) {
    final message = state.message!;
    final n = message.notification;
    final navigator = Navigator.of(context);
    if (message.tapped) return _open(navigator, n);
    if (n.title.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(n.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          action: SnackBarAction(
            label: context.l10n.notifications.open,
            onPressed: () => _open(navigator, n),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    lazy: false,
    create: (_) => sl<PushBloc>()..add(const PushStarted()),
    child: BlocListener<PushBloc, PushState>(
      listenWhen: (a, b) => a.tick != b.tick,
      listener: _onMessage,
      child: child,
    ),
  );
}
