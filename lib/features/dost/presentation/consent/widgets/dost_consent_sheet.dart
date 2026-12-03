import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';

/// What Dost is, before the first chat (shown once per phone). [show]
/// completes with true when the person accepts.
class DostConsentSheet extends StatelessWidget {
  const DostConsentSheet({super.key});

  static const points = <(IconData, String)>[
    (Icons.smart_toy_outlined, 'Dost ek AI hai, insaan nahi'),
    (Icons.lock_outline_rounded, 'Chats sirf tumhare phone pe save hoti hain'),
    (
      Icons.cloud_outlined,
      'Reply ke liye messages Sarvam AI (India) ko jaate hain',
    ),
    (
      Icons.health_and_safety_outlined,
      'Ye therapist nahi hai — mushkil mein Tele-MANAS 14416 (free, 24×7)',
    ),
    (Icons.verified_user_outlined, 'Sirf 18+'),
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
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Dost se milo 👋', style: MelaText.h2(context)),
            const SizedBox(height: 4),
            Text(
              'Baat shuru karne se pehle ye jaan lo:',
              style: MelaText.muted(context),
            ),
            const SizedBox(height: 16),
            for (final (icon, text) in points)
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
              label: 'Samajh gaya, chalo 🙌',
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
