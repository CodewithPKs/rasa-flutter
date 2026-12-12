import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/web/app_download.dart';
import 'package:rasa/core/web/web_scope.dart';

import '../rasa_mark.dart';
import '../wine_panel.dart';
import 'get_app_card.dart';

/// The welcome screens (sign-in, picking a location) on the website on a
/// big screen: the screen keeps a phone's width on the right, beside a wine
/// panel with the brand and the phone app's QR code. Anywhere else it is
/// [child] as it is.
class WebGateFrame extends StatelessWidget {
  const WebGateFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!context.wideWeb) return child;
    final media = MediaQuery.of(context);
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(child: _Welcome()),
          SizedBox(
            width: AppLayout.gate,
            // The screen lays itself out for the width it really has.
            child: MediaQuery(
              data: media.copyWith(
                size: Size(AppLayout.gate, media.size.height),
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final words = context.l10n.web;
    return WinePanel(
      key: const Key('webGate_welcome'),
      shape: const RoundedRectangleBorder(),
      shadow: false,
      focus: const Alignment(1.1, -0.2),
      padding: const EdgeInsets.all(AppSpace.xxl + AppSpace.lg),
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const RasaMark(size: 44),
                    const SizedBox(width: AppSpace.md),
                    Flexible(
                      child: Text(
                        words.appName,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: tones.art.champagne,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.xxl),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          words.welcomeTitle,
                          style: theme.textTheme.displayMedium?.copyWith(
                            color: tones.art.champagne,
                          ),
                        ),
                        const SizedBox(height: AppSpace.lg),
                        Text(
                          words.welcomeBody,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: tones.onPhoto,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (appDownloadOn)
                  Wrap(
                    spacing: AppSpace.xl,
                    runSpacing: AppSpace.lg,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      GetAppQr(
                        size: 112,
                        captionColor: tones.onPhoto.withValues(alpha: 0.8),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              words.cardTitle,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: tones.art.champagne,
                              ),
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              words.cardBody,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: tones.onPhoto,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  const SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
