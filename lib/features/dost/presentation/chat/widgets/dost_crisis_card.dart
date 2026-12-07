import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

/// Under a reply the server flagged as a crisis: real people to call, right
/// now. Plain words, no slang. It stays when the chat is reopened.
class DostCrisisCard extends StatelessWidget {
  const DostCrisisCard({super.key, required this.onCall});

  /// Opens the dialer with the number.
  final ValueChanged<String> onCall;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dost;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: MelaCard(
        key: const Key('dost_crisis'),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.health_and_safety_rounded,
                  color: AppColors.danger,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    words.crisisTitle,
                    style: const TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              words.crisisBody,
              style: const TextStyle(color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 14),
            MelaButton(
              key: const Key('dost_call_14416'),
              label: words.callTeleManas,
              icon: Icons.call_rounded,
              height: 48,
              onPressed: () => onCall('14416'),
            ),
            const SizedBox(height: 10),
            MelaButton(
              key: const Key('dost_call_112'),
              label: words.call112,
              icon: Icons.call_rounded,
              height: 48,
              style: MelaButtonStyle.pink,
              onPressed: () => onCall('112'),
            ),
          ],
        ),
      ),
    );
  }
}
