import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/sheets/app_picker_sheet.dart';

import '../../../domain/utils/dost_chat_rules.dart';

/// Long-press on a reply: "Report this reply". Says plainly what leaves the
/// phone. [show] completes with true when the person reports it.
class DostReportSheet extends StatelessWidget {
  const DostReportSheet({super.key});

  static Future<bool> show(BuildContext context) async {
    final report = await AppPickerSheet.show<bool>(
      context,
      builder: (_) => const DostReportSheet(),
    );
    return report ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dost;
    return AppPickerSheet(
      title: words.reportTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            words.reportNote(kDostReportContext),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          SecondaryButton(
            key: const Key('dost_report'),
            label: words.reportThisReply,
            destructive: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
  }
}
