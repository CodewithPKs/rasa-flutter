import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        AppSpace.xs,
        AppSpace.md,
        AppSpace.xs,
      ),
      child: Material(
        key: const Key('dost_limit'),
        color: colors.secondaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: colors.secondary.withValues(alpha: 0.4)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.lg,
            AppSpace.lg,
            AppSpace.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, style: theme.textTheme.titleSmall),
              if (offerPlus)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.xs),
                  child: Text(
                    words.plusMoreMessages,
                    key: const Key('dost_limit_plus'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTones.of(context).accentText,
                    ),
                  ),
                ),
              TextButton.icon(
                key: const Key('dost_limit_call'),
                onPressed: () => onCall('14416'),
                icon: const Icon(Icons.call_outlined, size: 18),
                label: Text(words.limitHelpline),
                style: TextButton.styleFrom(
                  foregroundColor: colors.secondary,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
