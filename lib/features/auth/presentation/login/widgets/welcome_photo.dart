import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_art.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';

/// The drawing sign-in opens with, the wordmark and the tagline on it. It runs
/// under the status bar and steps back while the keyboard is open.
class WelcomePhoto extends StatelessWidget {
  const WelcomePhoto({super.key, required this.compact});

  /// Short, to leave room for the keyboard.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final screen = MediaQuery.sizeOf(context).height;
    // What the form under it needs; the drawing takes the rest.
    final form =
        136 +
        MediaQuery.textScalerOf(context).scale(52) +
        MediaQuery.paddingOf(context).bottom;

    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.change),
      curve: AppMotion.curve,
      color: tones.art.night,
      height: compact ? screen * 0.3 : screen - form,
      child: Stack(
        fit: StackFit.expand,
        children: [
          HeatArt(
            focus: compact
                ? const Alignment(0.62, -0.5)
                : const Alignment(0, -0.32),
            zoom: compact ? 0.42 : 0.72,
          ),
          // The words sit on the drawing while it is short.
          if (compact) const PhotoScrim(strength: 0.9),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              0,
              AppSpace.page,
              // The form's sheet covers the last of it.
              AppSpace.md + AppRadius.lg,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Relaxxify',
                  style: (compact ? text.headlineLarge : text.displayLarge)
                      ?.copyWith(color: tones.onPhoto),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  context.l10n.auth.tagline,
                  style: text.headlineSmall?.copyWith(
                    color: tones.art.champagne,
                    fontSize: compact ? 16 : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
