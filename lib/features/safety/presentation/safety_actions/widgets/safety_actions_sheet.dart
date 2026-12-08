import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/choice_grid.dart';
import 'package:rasa/features/safety/presentation/widgets/wine_intro.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/safety_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';
import 'package:rasa/core/widgets/sheets/app_picker_sheet.dart';

import '../../../domain/entities/safety_entities.dart';
import '../../utils/safety_failure_message.dart';
import '../../widgets/danger_button.dart';
import '../../widgets/safety_row.dart';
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
    return AppPickerSheet.show<SafetyOutcome>(
      context,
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
        child: BlocBuilder<SafetyActionsBloc, SafetyActionsState>(
          builder: (context, state) => switch (state.step) {
            SafetyStep.menu => _menu(context),
            SafetyStep.report => _report(context, state),
            SafetyStep.block => _block(context, state),
          },
        ),
      ),
    );
  }

  Widget _menu(BuildContext context) {
    final bloc = context.read<SafetyActionsBloc>();
    final words = context.l10n.safety;
    return AppPickerSheet(
      title: targetName,
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SafetyRow(
              key: const Key('safety_menuReport'),
              icon: Icons.flag_outlined,
              title: words.reportPerson(targetName),
              hint: words.reportPersonHint,
              onTap: () => bloc.add(const SafetyStepChosen(SafetyStep.report)),
            ),
            AppCard.divider(context),
            SafetyRow(
              key: const Key('safety_menuBlock'),
              icon: Icons.block_rounded,
              title: words.blockPerson(targetName),
              hint: words.blockPersonHint,
              onTap: () => bloc.add(const SafetyStepChosen(SafetyStep.block)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _report(BuildContext context, SafetyActionsState state) {
    final theme = Theme.of(context);
    final bloc = context.read<SafetyActionsBloc>();
    final words = context.l10n.safety;
    final urgent =
        state.reason == ReportReason.underage ||
        state.reason == ReportReason.harassment;
    return AppPickerSheet(
      title: words.reportPerson(targetName),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._failure(context, state),
          if (urgent)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
              child: Text(
                words.dangerCall112,
                style: theme.textTheme.titleSmall,
              ),
            ),
          DangerButton(
            key: const Key('report_submit'),
            label: words.sendReport,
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(words.reportIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpace.lg),
          ChoiceGrid(
            children: [
              for (final r in ReportReason.values)
                ChoiceTile(
                  key: Key('report_reason_${r.apiValue}'),
                  icon: _reasonIcon(r),
                  label: _reasonLabel(words, r),
                  selected: state.reason == r,
                  onTap: () => bloc.add(ReportReasonPicked(r)),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          const SizedBox(height: AppSpace.md),
          Text(words.reportDetailsLabel, style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpace.sm),
          KeyedSubtree(
            key: const Key('report_detailsField'),
            child:
                UniversalFormField(
                  fieldType: UFFType.text,
                  label: '',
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
            onChanged: (v) => bloc.add(ReportAlsoBlockToggled(v)),
            title: Text(
              words.alsoBlock(targetName),
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _block(BuildContext context, SafetyActionsState state) {
    final words = context.l10n.safety;
    return AppPickerSheet(
      title: words.block,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._failure(context, state),
          DangerButton(
            key: const Key('block_confirm'),
            label: words.block,
            isLoading: state.busy,
            onPressed: () => context.read<SafetyActionsBloc>().add(
              BlockConfirmed(targetUserId),
            ),
          ),
        ],
      ),
      // The question is in the body, where a long name wraps.
      child: WineIntro(
        title: words.blockQuestion(targetName),
        body: words.blockExplainer,
      ),
    );
  }

  static List<Widget> _failure(BuildContext context, SafetyActionsState state) {
    final theme = Theme.of(context);
    final failure = state.failure;
    return [
      if (failure != null)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.md),
          child: Text(
            safetyFailureMessage(failure, context.l10n),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ),
    ];
  }

  static IconData _reasonIcon(ReportReason reason) => switch (reason) {
    ReportReason.harassment => Icons.warning_amber_rounded,
    ReportReason.scam => Icons.currency_rupee_rounded,
    ReportReason.fakeProfile => Icons.person_off_outlined,
    ReportReason.solicitation => Icons.speaker_notes_off_outlined,
    ReportReason.paidCompanionship => Icons.sell_outlined,
    ReportReason.nudity => Icons.no_photography_outlined,
    ReportReason.underage => Icons.no_adult_content_rounded,
    ReportReason.other => Icons.more_horiz_rounded,
  };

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
