import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';

import '../../utils/safety_failure_message.dart';
import '../bloc/blocked_users_bloc.dart';

class BlockedUsersPage extends StatelessWidget {
  const BlockedUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BlockedUsersBloc>()..add(const BlockedUsersOpened()),
      child: const _BlockedUsersView(),
    );
  }
}

class _BlockedUsersView extends StatelessWidget {
  const _BlockedUsersView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<BlockedUsersBloc, BlockedUsersState>(
      listenWhen: (a, b) => a.failureTick != b.failureTick,
      listener: (context, state) {
        final failure = state.failure;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              failure == null
                  ? context.l10n.safety.unblockFailed
                  : safetyFailureMessage(failure, context.l10n),
            ),
          ),
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: Text(
            context.l10n.safety.blockedPeople,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: MelaBackground(
          child: BlocBuilder<BlockedUsersBloc, BlockedUsersState>(
            builder: (context, state) {
              final bloc = context.read<BlockedUsersBloc>();
              switch (state.status) {
                case BlockedUsersStatus.initial:
                case BlockedUsersStatus.loading:
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  );
                case BlockedUsersStatus.failure:
                  final failure = state.failure;
                  return ReloadWidget(
                    errorMessage: failure == null
                        ? context.l10n.safety.loadFailed
                        : safetyFailureMessage(failure, context.l10n),
                    onReload: () => bloc.add(const BlockedUsersOpened()),
                  );
                case BlockedUsersStatus.ready:
                  if (state.people.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          context.l10n.safety.noneBlocked,
                          textAlign: TextAlign.center,
                          style: MelaText.muted(context),
                        ),
                      ),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                    children: [
                      MelaCard(
                        child: Column(
                          children: [
                            for (var i = 0; i < state.people.length; i++) ...[
                              if (i != 0)
                                const Divider(height: 1, color: AppColors.line),
                              _row(context, state, i),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, BlockedUsersState state, int i) {
    final words = context.l10n.safety;
    final p = state.people[i];
    final name = p.name.isEmpty ? words.unnamedPerson : p.name;
    final busy = state.busyId == p.userId;
    return ListTile(
      key: Key('blocked_${p.userId}'),
      leading: MelaAvatar(
        url: p.photo.isEmpty ? null : p.photo,
        initial: name[0],
        size: 44,
        seed: i,
      ),
      title: Text(name, style: const TextStyle(color: AppColors.fg)),
      trailing: busy
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.accent,
              ),
            )
          : TextButton(
              key: Key('unblock_${p.userId}'),
              onPressed: () async {
                final bloc = context.read<BlockedUsersBloc>();
                final ok = await AppInfoSheet.show(
                  context,
                  title: words.unblockQuestion(name),
                  message: words.unblockExplainer,
                  actionLabel: words.unblock,
                );
                if (ok) bloc.add(UnblockPressed(p.userId));
              },
              child: Text(words.unblock),
            ),
    );
  }
}
