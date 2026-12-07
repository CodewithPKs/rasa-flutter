import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/widgets/icon_list_tile.dart';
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
      icon: Icons.flag_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          IconListTile(
            key: const Key('dost_report'),
            icon: Icons.flag_rounded,
            title: words.reportThisReply,
            showChevron: true,
            onTap: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 8),
          Text(
            words.reportNote(kDostReportContext),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
