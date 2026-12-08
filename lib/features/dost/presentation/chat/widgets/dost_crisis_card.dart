import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';

/// Under a reply the server flagged as a crisis: real people to call, right
/// now. Plain words, no slang, and the strongest thing on the screen. It
/// stays when the chat is reopened.
class DostCrisisCard extends StatelessWidget {
  const DostCrisisCard({super.key, required this.onCall});

  /// Opens the dialer with the number.
  final ValueChanged<String> onCall;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dost;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // Not the kit's buttons: they cut a long label short, and the number must
    // be readable at any text size.
    final shape = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 56)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
      textStyle: WidgetStatePropertyAll(theme.textTheme.titleMedium),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
      child: Material(
        key: const Key('dost_crisis'),
        color: colors.errorContainer,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: colors.error, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.health_and_safety_outlined,
                    color: colors.error,
                    size: 28,
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        words.crisisTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                words.crisisBody,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onErrorContainer,
                ),
              ),
              const SizedBox(height: AppSpace.page),
              FilledButton.icon(
                key: const Key('dost_call_14416'),
                onPressed: () => onCall('14416'),
                icon: const Icon(Icons.call_rounded, size: 20),
                label: Text(words.callTeleManas, textAlign: TextAlign.center),
                style: shape.copyWith(
                  backgroundColor: WidgetStatePropertyAll(colors.error),
                  foregroundColor: WidgetStatePropertyAll(colors.onError),
                ),
              ),
              const SizedBox(height: AppSpace.md),
              OutlinedButton.icon(
                key: const Key('dost_call_112'),
                onPressed: () => onCall('112'),
                icon: const Icon(Icons.call_rounded, size: 20),
                label: Text(words.call112, textAlign: TextAlign.center),
                style: shape.copyWith(
                  foregroundColor: WidgetStatePropertyAll(
                    colors.onErrorContainer,
                  ),
                  side: WidgetStatePropertyAll(
                    BorderSide(color: colors.error, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
