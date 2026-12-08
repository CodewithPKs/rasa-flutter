import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/dost_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';

import '../../widgets/dost_identity.dart';

/// What Dost is, before the first chat (shown once per phone). Plain words in
/// both languages. [show] completes with true when the person accepts.
class DostConsentSheet extends StatelessWidget {
  const DostConsentSheet({super.key});

  /// Each thing the person should know, with its icon, in [words]' language.
  static List<(IconData, String)> points(DostStrings words) => [
    (Icons.smart_toy_outlined, words.consentIsAi),
    (Icons.lock_outline_rounded, words.consentChatsOnPhone),
    (Icons.cloud_outlined, words.consentSentToProvider),
    (Icons.health_and_safety_outlined, words.consentNotTherapy),
    (Icons.verified_user_outlined, words.consentAdultsOnly),
  ];

  static Future<bool> show(BuildContext context) async {
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const DostConsentSheet(),
    );
    return accepted ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final words = context.l10n.dost;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.page,
          AppSpace.sm,
          AppSpace.page,
          AppSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const DostMark(size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      words.consentTitle,
                      style: theme.textTheme.headlineLarge,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                const DostAiTag(),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            Text(
              words.consentIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            for (final (icon, text) in points(words))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: colors.secondary,
                        borderRadius: AppRadius.smAll,
                      ),
                      child: Icon(icon, color: colors.onSecondary, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(text, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpace.sm),
            PrimaryButton(
              key: const Key('dost_consent_ok'),
              label: words.consentAccept,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
