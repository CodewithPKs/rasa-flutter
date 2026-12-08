import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/utils/input_rules.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/sheets/app_picker_sheet.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';

import '../../../domain/entities/stay_entities.dart';

/// Asks for the UPI ID and the name on the account; null when dismissed.
Future<HostPayout?> askForPayout(BuildContext context, HostPayout current) =>
    AppPickerSheet.show<HostPayout>(
      context,
      builder: (_) => _PayoutSheet(current),
    );

/// Asks for the guest's 4-digit check-in code; null when dismissed.
Future<String?> askForCheckInCode(BuildContext context) =>
    AppPickerSheet.show<String>(context, builder: (_) => const _CodeSheet());

/// Asks why, before something that refunds the guest; null when dismissed.
Future<String?> askForReason(
  BuildContext context, {
  required String title,
  required String hint,
  required String action,
  required bool required,
}) => AppPickerSheet.show<String>(
  context,
  builder: (_) => _ReasonSheet(
    title: title,
    hint: hint,
    action: action,
    required: required,
  ),
);

/// A question, its fields and one button, kept above the keyboard. The title
/// wraps: what is being asked about money must be read in full.
class _AskSheet extends StatelessWidget {
  const _AskSheet({
    required this.icon,
    required this.title,
    this.body,
    required this.children,
  });

  final IconData icon;

  final String title;
  final String? body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.page,
        0,
        AppSpace.page,
        AppSpace.page +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              FireTile(icon: icon, size: 52),
              const SizedBox(width: AppSpace.lg),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.headlineMedium),
                ),
              ),
            ],
          ),
          if (body != null) ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              body!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: AppSpace.page),
          ...children,
        ],
      ),
    );
  }
}

class _PayoutSheet extends StatefulWidget {
  const _PayoutSheet(this.current);
  final HostPayout current;

  @override
  State<_PayoutSheet> createState() => _PayoutSheetState();
}

class _PayoutSheetState extends State<_PayoutSheet> {
  late String _upi = widget.current.upiId;
  late String _name = widget.current.accountName;

  bool get _upiOk => HostPayout.validUpi(_upi);
  bool get _ok => _upiOk && _name.trim().length >= 2;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return _AskSheet(
      icon: Icons.account_balance_rounded,
      title: words.payoutTitle,
      body: words.payoutBody,
      children: [
        LabelledTextField(
          key: const Key('host_payoutUpiField'),
          label: words.upiId,
          hint: words.upiIdHint,
          value: _upi,
          type: TextInputType.emailAddress,
          maxLength: 120,
          formatters: [InputRules.upiId],
          validator: (v) => HostPayout.validUpi(v) ? null : words.upiIdInvalid,
          onChanged: (v) => setState(() => _upi = v.trim()),
        ),
        const SizedBox(height: AppSpace.lg),
        LabelledTextField(
          key: const Key('host_payoutNameField'),
          label: words.accountName,
          hint: words.accountNameHint,
          value: _name,
          maxLength: 80,
          validator: (v) =>
              v.trim().length < 2 ? context.l10n.common.required : null,
          onChanged: (v) => setState(() => _name = v),
        ),
        const SizedBox(height: AppSpace.xl),
        PrimaryButton(
          key: const Key('host_payoutSave'),
          label: context.l10n.common.save,
          onPressed: _ok
              ? () => Navigator.of(
                  context,
                ).pop(HostPayout(upiId: _upi.trim(), accountName: _name.trim()))
              : null,
        ),
      ],
    );
  }
}

class _CodeSheet extends StatefulWidget {
  const _CodeSheet();

  @override
  State<_CodeSheet> createState() => _CodeSheetState();
}

class _CodeSheetState extends State<_CodeSheet> {
  String _code = '';

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    return _AskSheet(
      icon: Icons.key_rounded,
      title: words.guestCodeTitle,
      body: words.guestCodeBody,
      children: [
        LabelledTextField(
          key: const Key('host_codeField'),
          label: words.codeLabel,
          hint: '1234',
          value: '',
          type: TextInputType.number,
          maxLength: 4,
          formatters: [InputRules.digits],
          onChanged: (v) => setState(() => _code = v),
        ),
        const SizedBox(height: AppSpace.xl),
        PrimaryButton(
          key: const Key('host_codeConfirm'),
          label: words.checkIn,
          onPressed: _code.length == 4
              ? () => Navigator.of(context).pop(_code)
              : null,
        ),
      ],
    );
  }
}

class _ReasonSheet extends StatefulWidget {
  const _ReasonSheet({
    required this.title,
    required this.hint,
    required this.action,
    required this.required,
  });
  final String title;
  final String hint;
  final String action;
  final bool required;

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  String _reason = '';

  @override
  Widget build(BuildContext context) => _AskSheet(
    icon: Icons.event_busy_rounded,
    title: widget.title,
    children: [
      LabelledTextField(
        key: const Key('host_reasonField'),
        label: context.l10n.stays.reason,
        hint: widget.hint,
        value: '',
        maxLines: 3,
        maxLength: 300,
        onChanged: (v) => setState(() => _reason = v),
      ),
      const SizedBox(height: AppSpace.lg),
      SecondaryButton(
        key: const Key('host_reasonConfirm'),
        label: widget.action,
        destructive: true,
        onPressed: widget.required && _reason.trim().isEmpty
            ? null
            : () => Navigator.of(context).pop(_reason.trim()),
      ),
    ],
  );
}
