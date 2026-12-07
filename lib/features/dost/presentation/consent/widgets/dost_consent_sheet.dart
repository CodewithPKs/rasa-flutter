import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/dost_strings.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';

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
      backgroundColor: AppColors.surface,
      builder: (_) => const DostConsentSheet(),
    );
    return accepted ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dost;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(words.consentTitle, style: MelaText.h2(context)),
            const SizedBox(height: 4),
            Text(words.consentIntro, style: MelaText.muted(context)),
            const SizedBox(height: 16),
            for (final (icon, text) in points(words))
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: AppColors.accent, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        text,
                        style: const TextStyle(
                          color: AppColors.fg,
                          fontSize: 15,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            MelaButton(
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
