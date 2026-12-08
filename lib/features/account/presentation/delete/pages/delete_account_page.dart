import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/account_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/quiet_rows.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/safety/presentation/widgets/wine_intro.dart';

import '../../../domain/entities/deletion_check.dart';
import '../../../domain/failures/account_failures.dart';
import '../bloc/delete_account_bloc.dart';

/// "Delete account": what goes, what has to stay, anything to finish first,
/// and one button that needs a tick before it works.
class DeleteAccountPage extends StatelessWidget {
  const DeleteAccountPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<DeleteAccountBloc>()..add(const DeleteAccountOpened()),
    child: const _DeleteAccountView(),
  );
}

class _DeleteAccountView extends StatefulWidget {
  const _DeleteAccountView();

  @override
  State<_DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends State<_DeleteAccountView> {
  bool _understood = false;

  static String _message(Failure failure, AppStrings words) =>
      switch (failure) {
        NetworkFailure() => words.common.noInternet,
        DeletionBlockedFailure() => words.account.blockedTitle,
        _ => words.common.somethingBroke,
      };

  void _onOutcome(BuildContext context, DeleteAccountState state) {
    final words = context.l10n;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (state.status == DeleteAccountStatus.deleted) {
      messenger.showSnackBar(
        SnackBar(content: Text(words.account.deletedNotice)),
      );
      final auth = context.read<AuthBloc>();
      Navigator.of(context).popUntil((r) => r.isFirst);
      auth.add(const AuthSignOutRequested());
    } else if (state.failure != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(_message(state.failure!, words))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DeleteAccountBloc, DeleteAccountState>(
      listenWhen: (a, b) =>
          a.noticeTick != b.noticeTick ||
          (a.status != b.status && b.status == DeleteAccountStatus.deleted),
      listener: _onOutcome,
      builder: (context, state) {
        final busy =
            state.status == DeleteAccountStatus.deleting ||
            state.status == DeleteAccountStatus.deleted;
        return PopScope(
          canPop: !busy,
          child: Scaffold(
            body: Column(
              children: [
                PageHeader(
                  title: context.l10n.account.deleteTitle,
                  onBack: busy ? null : () => Navigator.of(context).maybePop(),
                ),
                Expanded(child: _content(context, state)),
                if (state.status != DeleteAccountStatus.failure &&
                    state.status != DeleteAccountStatus.loading)
                  StickyActionBar(action: _action(context, state, busy)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _action(BuildContext context, DeleteAccountState state, bool busy) {
    final words = context.l10n.account;
    final bloc = context.read<DeleteAccountBloc>();
    if (!state.check.canDelete) {
      return SecondaryButton(
        key: const Key('deleteAccount_checkAgain'),
        label: words.checkAgain,
        onPressed: () => bloc.add(const DeleteAccountOpened()),
      );
    }
    return SecondaryButton(
      key: const Key('deleteAccount_delete'),
      label: words.deleteButton,
      leadingIcon: Icons.delete_forever_rounded,
      destructive: true,
      isLoading: busy,
      onPressed: _understood
          ? () => bloc.add(const DeleteAccountConfirmed())
          : null,
    );
  }

  Widget _content(BuildContext context, DeleteAccountState state) {
    if (state.status == DeleteAccountStatus.failure) {
      return ReloadWidget(
        errorMessage: _message(state.failure!, context.l10n),
        onReload: () =>
            context.read<DeleteAccountBloc>().add(const DeleteAccountOpened()),
      );
    }
    final loading = state.status == DeleteAccountStatus.loading;
    final check = loading ? const DeletionCheck(canDelete: true) : state.check;
    final list = ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.xxl,
      ),
      children: check.canDelete
          ? _whatHappens(context, check, enabled: !loading)
          : _unfinished(context, check),
    );
    return loading ? AppSkeleton(child: IgnorePointer(child: list)) : list;
  }

  List<Widget> _unfinished(BuildContext context, DeletionCheck check) {
    final words = context.l10n.account;
    return [
      Reveal(
        child: WineIntro(
          title: words.blockedTitle,
          body: words.blockedBody,
          trailing: const PanelIcon(icon: Icons.hourglass_top_rounded),
        ),
      ),
      const SizedBox(height: AppSpace.page),
      Reveal(
        order: 1,
        child: _facts([for (final b in check.blockers) _blocker(words, b)]),
      ),
    ];
  }

  static (IconData, String) _blocker(AccountStrings words, DeletionBlocker b) =>
      switch (b) {
        DeletionBlocker.businessAccount => (
          Icons.storefront_rounded,
          words.blockerBusiness,
        ),
        DeletionBlocker.spaBookings => (Icons.spa_rounded, words.blockerSpa),
        DeletionBlocker.trips => (Icons.luggage_rounded, words.blockerTrips),
        DeletionBlocker.hostedStays => (
          Icons.vpn_key_rounded,
          words.blockerHosting,
        ),
        DeletionBlocker.hostPayouts => (
          Icons.account_balance_wallet_rounded,
          words.blockerPayouts,
        ),
        DeletionBlocker.hostedEvents => (
          Icons.celebration_rounded,
          words.blockerEvents,
        ),
      };

  static Widget _facts(List<(IconData, String)> facts) => AppCard(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpace.lg,
      vertical: AppSpace.sm,
    ),
    child: Column(
      children: [
        for (final (icon, title) in facts) FactRow(icon: icon, title: title),
      ],
    ),
  );

  List<Widget> _whatHappens(
    BuildContext context,
    DeletionCheck check, {
    required bool enabled,
  }) {
    final words = context.l10n.account;
    final theme = Theme.of(context);
    return [
      Reveal(
        child: WineIntro(
          title: words.deleteIntroTitle,
          body: words.deleteIntro,
          trailing: const PanelIcon(icon: Icons.heart_broken_rounded),
        ),
      ),
      const SizedBox(height: AppSpace.page),
      SectionHeader(title: words.deletedHeading),
      const SizedBox(height: AppSpace.sm),
      Reveal(
        order: 1,
        child: _facts([
          (Icons.person_off_rounded, words.deletedProfile),
          (Icons.speaker_notes_off_rounded, words.deletedChats),
          (Icons.no_accounts_rounded, words.deletedChecks),
          if (check.hasPlus) (Icons.workspace_premium_rounded, words.lostPlus),
          if (check.upcomingTickets > 0)
            (
              Icons.confirmation_number_rounded,
              words.lostTickets(check.upcomingTickets),
            ),
        ]),
      ),
      const SizedBox(height: AppSpace.page),
      SectionHeader(title: words.keptHeading),
      const SizedBox(height: AppSpace.sm),
      Text(
        words.kept,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: AppSpace.page),
      AppCard(
        padding: EdgeInsets.zero,
        child: CheckboxListTile(
          key: const Key('deleteAccount_understand'),
          value: _understood,
          onChanged: enabled
              ? (v) => setState(() => _understood = v ?? false)
              : null,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(words.understand, style: theme.textTheme.titleSmall),
        ),
      ),
    ];
  }
}
