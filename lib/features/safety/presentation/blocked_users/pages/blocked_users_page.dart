import 'package:flutter/material.dart';
import 'package:rasa/features/safety/presentation/widgets/wine_intro.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/app_avatar.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';

import '../../../domain/entities/safety_entities.dart';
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
        body: Column(
          children: [
            PageHeader(
              title: context.l10n.safety.blockedPeople,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: BlocBuilder<BlockedUsersBloc, BlockedUsersState>(
                builder: _content,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BlockedUsersState state) {
    switch (state.status) {
      case BlockedUsersStatus.initial:
      case BlockedUsersStatus.loading:
        return AppSkeleton(
          child: _list(const [
            BlockedUser(userId: '1', name: 'Someone'),
            BlockedUser(userId: '2', name: 'Someone else'),
            BlockedUser(userId: '3', name: 'Someone'),
          ], null),
        );
      case BlockedUsersStatus.failure:
        final failure = state.failure;
        return ReloadWidget(
          errorMessage: failure == null
              ? context.l10n.safety.loadFailed
              : safetyFailureMessage(failure, context.l10n),
          onReload: () =>
              context.read<BlockedUsersBloc>().add(const BlockedUsersOpened()),
        );
      case BlockedUsersStatus.ready:
        if (state.people.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              child: EmptyState(
                icon: Icons.block_rounded,
                title: context.l10n.safety.noneBlocked,
              ),
            ),
          );
        }
        return _list(state.people, state.busyId);
    }
  }

  Widget _list(List<BlockedUser> people, String? busyId) => ListView.builder(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.page,
      AppSpace.md,
      AppSpace.page,
      AppSpace.xxl,
    ),
    itemCount: people.length + 1,
    itemBuilder: (context, i) {
      if (i == 0) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.lg),
          child: WineIntro(
            body: context.l10n.safety.blockedPeopleHint,
            trailing: const PanelIcon(icon: Icons.shield_rounded),
          ),
        );
      }
      final person = people[i - 1];
      return Reveal(
        key: Key('blocked_${person.userId}'),
        order: i,
        child: _BlockedRow(person: person, busy: busyId == person.userId),
      );
    },
  );
}

class _BlockedRow extends StatelessWidget {
  const _BlockedRow({required this.person, required this.busy});
  final BlockedUser person;
  final bool busy;

  Future<void> _unblock(BuildContext context, String name) async {
    final bloc = context.read<BlockedUsersBloc>();
    final words = context.l10n.safety;
    final ok = await AppInfoSheet.show(
      context,
      title: words.unblockQuestion(name),
      message: words.unblockExplainer,
      actionLabel: words.unblock,
    );
    if (ok) bloc.add(UnblockPressed(person.userId));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.safety;
    final name = person.name.isEmpty ? words.unnamedPerson : person.name;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Row(
          children: [
            AppAvatar(name: name, url: person.photo),
            const SizedBox(width: 14),
            Expanded(
              child: Text(name, style: Theme.of(context).textTheme.titleMedium),
            ),
            const SizedBox(width: AppSpace.md),
            if (busy)
              const SizedBox.square(
                dimension: 48,
                child: Center(
                  child: SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 170),
                child: TextButton(
                  key: Key('unblock_${person.userId}'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.lg,
                    ),
                    backgroundColor: colors.surfaceContainerHighest,
                    foregroundColor: colors.onSurface,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => _unblock(context, name),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(words.unblock),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
