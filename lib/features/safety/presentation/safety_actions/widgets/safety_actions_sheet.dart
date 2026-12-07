import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/safety_strings.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/sheets/option_tile.dart';

import '../../../domain/entities/safety_entities.dart';
import '../../utils/safety_failure_message.dart';
import '../bloc/safety_actions_bloc.dart';

/// "⋮ → Report / Block" for a person, from any screen that shows one.
///
/// ```dart
/// final outcome = await SafetyActionsSheet.show(context,
///     targetUserId: id, targetName: 'Priya', reportContext: ReportContext.chat);
/// if (outcome?.blocked ?? false) Navigator.of(context).pop();
/// ```
class SafetyActionsSheet extends StatelessWidget {
  const SafetyActionsSheet({
    super.key,
    required this.targetUserId,
    required this.targetName,
    required this.reportContext,
    this.contextId,
    this.startAt = SafetyStep.menu,
  });

  final String targetUserId;
  final String targetName;
  final ReportContext reportContext;
  final String? contextId;
  final SafetyStep startAt;

  static Future<SafetyOutcome?> show(
    BuildContext context, {
    required String targetUserId,
    required String targetName,
    required ReportContext reportContext,
    String? contextId,
    SafetyStep startAt = SafetyStep.menu,
  }) {
    return showModalBottomSheet<SafetyOutcome>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (_) => SafetyActionsSheet(
        targetUserId: targetUserId,
        targetName: targetName,
        reportContext: reportContext,
        contextId: contextId,
        startAt: startAt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final bloc = sl<SafetyActionsBloc>();
        if (startAt != SafetyStep.menu) bloc.add(SafetyStepChosen(startAt));
        return bloc;
      },
      child: BlocListener<SafetyActionsBloc, SafetyActionsState>(
        listenWhen: (a, b) => a.outcome == null && b.outcome != null,
        listener: (context, state) => Navigator.of(context).pop(state.outcome),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: BlocBuilder<SafetyActionsBloc, SafetyActionsState>(
            builder: (context, state) => SingleChildScrollView(
              child: switch (state.step) {
                SafetyStep.menu => _menu(context),
                SafetyStep.report => _report(context, state),
                SafetyStep.block => _block(context, state),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _menu(BuildContext context) {
    final bloc = context.read<SafetyActionsBloc>();
    final words = context.l10n.safety;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(targetName, style: MelaText.h3(context)),
        const SizedBox(height: 12),
        OptionTile(
          key: const Key('safety_menuReport'),
          label: words.reportPerson(targetName),
          subtitle: words.reportPersonHint,
          icon: Icons.flag_rounded,
          selected: false,
          onTap: () => bloc.add(const SafetyStepChosen(SafetyStep.report)),
        ),
        OptionTile(
          key: const Key('safety_menuBlock'),
          label: words.blockPerson(targetName),
          subtitle: words.blockPersonHint,
          icon: Icons.block_rounded,
          selected: false,
          onTap: () => bloc.add(const SafetyStepChosen(SafetyStep.block)),
        ),
      ],
    );
  }

  Widget _report(BuildContext context, SafetyActionsState state) {
    final bloc = context.read<SafetyActionsBloc>();
    final words = context.l10n.safety;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(words.reportPerson(targetName), style: MelaText.h3(context)),
        const SizedBox(height: 4),
        Text(words.reportIntro, style: MelaText.muted(context, size: 12)),
        const SizedBox(height: 10),
        for (final r in ReportReason.values)
          OptionTile(
            key: Key('report_reason_${r.apiValue}'),
            label: _reasonLabel(words, r),
            selected: state.reason == r,
            onTap: () => bloc.add(ReportReasonPicked(r)),
          ),
        const SizedBox(height: 8),
        KeyedSubtree(
          key: const Key('report_detailsField'),
          child:
              UniversalFormField(
                fieldType: UFFType.text,
                label: words.reportDetailsLabel,
                initialValue: state.details,
                onChanged: (v) =>
                    bloc.add(ReportDetailsChanged((v ?? '').toString())),
              ).build(
                textInputConfig: TextInputConfig(
                  hintText: words.reportDetailsHint,
                  maxLines: 3,
                  maxLength: 1000,
                ),
              ),
        ),
        SwitchListTile(
          key: const Key('report_alsoBlock'),
          contentPadding: EdgeInsets.zero,
          value: state.alsoBlock,
          activeThumbColor: AppColors.accentInk,
          activeTrackColor: AppColors.accent,
          onChanged: (v) => bloc.add(ReportAlsoBlockToggled(v)),
          title: Text(
            words.alsoBlock(targetName),
            style: const TextStyle(color: AppColors.fg),
          ),
        ),
        if (state.failure != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              safetyFailureMessage(state.failure!, context.l10n),
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        if (state.reason == ReportReason.underage ||
            state.reason == ReportReason.harassment)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              words.dangerCall112,
              style: MelaText.muted(context, size: 12),
            ),
          ),
        MelaButton(
          key: const Key('report_submit'),
          label: words.sendReport,
          style: MelaButtonStyle.pink,
          isLoading: state.busy,
          onPressed: state.canReport
              ? () => bloc.add(
                  ReportSubmitted(
                    targetUserId: targetUserId,
                    context: reportContext,
                    contextId: contextId,
                  ),
                )
              : null,
        ),
      ],
    );
  }

  Widget _block(BuildContext context, SafetyActionsState state) {
    final bloc = context.read<SafetyActionsBloc>();
    final words = context.l10n.safety;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(words.blockQuestion(targetName), style: MelaText.h3(context)),
        const SizedBox(height: 8),
        Text(words.blockExplainer, style: MelaText.muted(context)),
        if (state.failure != null) ...[
          const SizedBox(height: 8),
          Text(
            safetyFailureMessage(state.failure!, context.l10n),
            style: const TextStyle(color: AppColors.danger),
          ),
        ],
        const SizedBox(height: 16),
        MelaButton(
          key: const Key('block_confirm'),
          label: words.block,
          style: MelaButtonStyle.pink,
          isLoading: state.busy,
          onPressed: () => bloc.add(BlockConfirmed(targetUserId)),
        ),
      ],
    );
  }

  /// The words for each report reason, in the app language.
  static String _reasonLabel(SafetyStrings words, ReportReason reason) =>
      switch (reason) {
        ReportReason.harassment => words.reasonHarassment,
        ReportReason.scam => words.reasonScam,
        ReportReason.fakeProfile => words.reasonFakeProfile,
        ReportReason.solicitation => words.reasonSolicitation,
        ReportReason.paidCompanionship => words.reasonPaidCompanionship,
        ReportReason.nudity => words.reasonNudity,
        ReportReason.underage => words.reasonUnderage,
        ReportReason.other => words.reasonOther,
      };
}
