import 'package:flutter/material.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/web/app_download.dart';

import '../wine_panel.dart';

/// The QR code of the phone app's download, for someone on a computer to
/// scan with their phone, with a line saying so. Nothing without a download
/// link.
class GetAppQr extends StatelessWidget {
  const GetAppQr({super.key, this.size = 132, this.captionColor});

  final double size;

  /// The caption's colour; null is the theme's quiet text.
  final Color? captionColor;

  @override
  Widget build(BuildContext context) {
    if (!appDownloadOn) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The picture has its own white margin, which the code needs.
        ClipRRect(
          borderRadius: AppRadius.smAll,
          child: Image.asset(
            AppAssets.getAppQr,
            key: const Key('getApp_qr'),
            width: size,
            height: size,
            filterQuality: FilterQuality.none,
            semanticLabel: context.l10n.web.scanHint,
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        Text(
          context.l10n.web.scanHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: captionColor ?? theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// A wine card about the phone app: what lives there and its QR code. For
/// the side of the website on a big screen.
class GetAppCard extends StatelessWidget {
  const GetAppCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final words = context.l10n.web;
    return WinePanel(
      key: const Key('getApp_card'),
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            words.cardTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: tones.art.champagne,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            words.cardBody,
            style: theme.textTheme.bodyMedium?.copyWith(color: tones.onPhoto),
          ),
          if (appDownloadOn) ...[
            const SizedBox(height: AppSpace.xl),
            Center(
              child: GetAppQr(
                captionColor: tones.onPhoto.withValues(alpha: 0.8),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
