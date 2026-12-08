import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';

import '../../utils/safety_failure_message.dart';
import '../bloc/trusted_contacts_bloc.dart';
import '../widgets/circle_of_three.dart';
import '../widgets/trusted_contact_fields.dart';

/// Up to 3 people the SOS texts. Pops with the saved list.
class TrustedContactsPage extends StatelessWidget {
  const TrustedContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<TrustedContactsBloc>()..add(const TrustedContactsOpened()),
      child: const _TrustedContactsView(),
    );
  }
}

class _TrustedContactsView extends StatelessWidget {
  const _TrustedContactsView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<TrustedContactsBloc, TrustedContactsState>(
      listenWhen: (a, b) => a.savedTick != b.savedTick && b.saved != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.safety.contactsSaved)),
        );
        Navigator.of(context).pop(state.saved);
      },
      child: Scaffold(
        body: Column(
          children: [
            PageHeader(
              title: context.l10n.safety.trustedContacts,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: BlocBuilder<TrustedContactsBloc, TrustedContactsState>(
                builder: _content,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, TrustedContactsState state) {
    final bloc = context.read<TrustedContactsBloc>();
    final words = context.l10n.safety;
    final failure = state.failure;
    final loading =
        state.status == TrustedContactsStatus.loading ||
        state.status == TrustedContactsStatus.initial;
    if (state.status == TrustedContactsStatus.failure) {
      return ReloadWidget(
        errorMessage: failure == null
            ? words.contactsLoadFailed
            : safetyFailureMessage(failure, context.l10n),
        onReload: () => bloc.add(const TrustedContactsOpened()),
      );
    }
    if (loading) {
      return AppSkeleton(child: IgnorePointer(child: _people(context, state)));
    }
    return Column(
      children: [
        Expanded(child: _people(context, state)),
        StickyActionBar(
          action: PrimaryButton(
            key: const Key('trusted_save'),
            label: context.l10n.common.save,
            isLoading: state.saving,
            onPressed: state.canSave
                ? () => bloc.add(const TrustedContactsSaved())
                : null,
          ),
        ),
      ],
    );
  }

  Widget _people(BuildContext context, TrustedContactsState state) {
    final theme = Theme.of(context);
    final bloc = context.read<TrustedContactsBloc>();
    final words = context.l10n.safety;
    final failure = state.failure;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.xxl,
      ),
      children: [
        WinePanel.rings(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleOfThree(
                names: [for (final r in state.rows) r.name],
                places: kMaxTrustedContacts,
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                words.trustedContactsExplainer,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppTones.of(context).onPhoto,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        for (final r in state.rows)
          Padding(
            key: ValueKey('trusted_row_${r.id}'),
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: TrustedContactFields(contact: r),
          ),
        if (state.rows.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xl),
            child: Text(
              words.noTrustedContacts,
              style: theme.textTheme.titleMedium,
            ),
          ),
        if (state.canAdd)
          SecondaryButton(
            key: const Key('trusted_add'),
            label: words.addPerson,
            leadingIcon: Icons.add_rounded,
            onPressed: () => bloc.add(const TrustedContactAdded()),
          ),
        if (failure != null) ...[
          const SizedBox(height: AppSpace.lg),
          Text(
            safetyFailureMessage(failure, context.l10n),
            key: const Key('trusted_error'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}
