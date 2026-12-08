import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// The safety tips on one wine panel, each with its own picture.
class SafetyTips extends StatelessWidget {
  const SafetyTips({super.key});

  /// In the order of `SafetyStrings.tips`.
  static const List<IconData> _icons = [
    Icons.storefront_rounded,
    Icons.videocam_off_rounded,
    Icons.money_off_rounded,
    Icons.home_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final style = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: tones.onPhoto);
    return WinePanel.rings(
      focus: const Alignment(1, 1),
      child: Column(
        spacing: AppSpace.lg,
        children: [
          for (final (i, tip) in context.l10n.safety.tips.indexed)
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: tones.art.champagne,
                  child: Icon(
                    i < _icons.length ? _icons[i] : Icons.check_rounded,
                    size: 19,
                    color: tones.art.wine,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(tip, style: style)),
              ],
            ),
        ],
      ),
    );
  }
}
