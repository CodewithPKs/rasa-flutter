import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

/// Above the input when nothing more can be sent today: why (the server's
/// words, or the app's own), Plus for free members, and Tele-MANAS — help is
/// never limited.
class DostLockBanner extends StatelessWidget {
  const DostLockBanner({
    super.key,
    required this.message,
    required this.offerPlus,
    required this.onCall,
  });

  final String message;

  /// Adds "Rasa Plus gets you 100 messages a day".
  final bool offerPlus;

  /// Opens the dialer with the number.
  final ValueChanged<String> onCall;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dost;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: MelaCard(
        key: const Key('dost_limit'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.nights_stay_rounded,
                  color: AppColors.accent,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            if (offerPlus)
              Padding(
                padding: const EdgeInsets.only(left: 30, top: 4),
                child: Text(
                  words.plusMoreMessages,
                  key: const Key('dost_limit_plus'),
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            TextButton.icon(
              key: const Key('dost_limit_call'),
              onPressed: () => onCall('14416'),
              icon: const Icon(Icons.call_rounded, size: 16),
              label: Text(words.limitHelpline),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.leaf,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
