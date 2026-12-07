import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/reload_widget.dart';

import '../../utils/safety_failure_message.dart';
import '../bloc/trusted_contacts_bloc.dart';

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
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: Text(
            context.l10n.safety.trustedContacts,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: MelaBackground(
          child: BlocBuilder<TrustedContactsBloc, TrustedContactsState>(
            builder: (context, state) {
              final bloc = context.read<TrustedContactsBloc>();
              final words = context.l10n.safety;
              final failure = state.failure;
              if (state.status == TrustedContactsStatus.loading ||
                  state.status == TrustedContactsStatus.initial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                );
              }
              if (state.status == TrustedContactsStatus.failure) {
                return ReloadWidget(
                  errorMessage: failure == null
                      ? words.contactsLoadFailed
                      : safetyFailureMessage(failure, context.l10n),
                  onReload: () => bloc.add(const TrustedContactsOpened()),
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                children: [
                  Text(
                    words.trustedContactsExplainer,
                    style: MelaText.muted(context),
                  ),
                  const SizedBox(height: 16),
                  for (final r in state.rows) ...[
                    _row(context, r),
                    const SizedBox(height: 12),
                  ],
                  if (state.rows.isEmpty)
                    MelaCard(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        words.noTrustedContacts,
                        style: MelaText.muted(context),
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (state.canAdd)
                    MelaButton(
                      key: const Key('trusted_add'),
                      label: words.addPerson,
                      icon: Icons.person_add_alt_1_rounded,
                      style: MelaButtonStyle.line,
                      onPressed: () => bloc.add(const TrustedContactAdded()),
                    ),
                  if (failure != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      safetyFailureMessage(failure, context.l10n),
                      key: const Key('trusted_error'),
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  ],
                  const SizedBox(height: 20),
                  MelaButton(
                    key: const Key('trusted_save'),
                    label: context.l10n.common.save,
                    isLoading: state.saving,
                    onPressed: state.canSave
                        ? () => bloc.add(const TrustedContactsSaved())
                        : null,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, ContactDraft r) {
    final bloc = context.read<TrustedContactsBloc>();
    final words = context.l10n.safety;
    return MelaCard(
      key: ValueKey('trusted_row_${r.id}'),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                KeyedSubtree(
                  key: Key('trusted_name_${r.id}'),
                  child:
                      UniversalFormField(
                        fieldType: UFFType.text,
                        label: words.contactName,
                        initialValue: r.name,
                        onChanged: (v) => bloc.add(
                          TrustedContactEdited(
                            r.id,
                            name: (v ?? '').toString(),
                          ),
                        ),
                      ).build(
                        textInputConfig: TextInputConfig(
                          hintText: words.contactNameHint,
                          maxLength: 40,
                        ),
                      ),
                ),
                const SizedBox(height: 8),
                KeyedSubtree(
                  key: Key('trusted_phone_${r.id}'),
                  child:
                      UniversalFormField(
                        fieldType: UFFType.text,
                        label: words.contactPhone,
                        initialValue: r.phone,
                        onChanged: (v) => bloc.add(
                          TrustedContactEdited(
                            r.id,
                            phone: (v ?? '').toString(),
                          ),
                        ),
                      ).build(
                        textInputConfig: TextInputConfig(
                          hintText: '98765 43210',
                          textInputType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9+ ]'),
                            ),
                          ],
                        ),
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            key: Key('trusted_remove_${r.id}'),
            tooltip: words.removeContact,
            icon: const Icon(Icons.close_rounded, color: AppColors.muted),
            onPressed: () => bloc.add(TrustedContactRemoved(r.id)),
          ),
        ],
      ),
    );
  }
}
