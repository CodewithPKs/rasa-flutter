import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

import 'viewfinder.dart';

/// Where a check stands, said plainly: an icon in its tone in the middle of
/// the camera's frame, a title and what happens next.
class VerifyStatusBlock extends StatelessWidget {
  const VerifyStatusBlock({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final body = this.body;
    return WinePanel.rings(
      focus: const Alignment(0, -0.4),
      padding: const EdgeInsets.all(AppSpace.xl),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Viewfinder(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: theme.colorScheme.surfaceContainerLow,
                child: Icon(icon, color: color, size: 40),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: body == null
                  ? theme.textTheme.titleMedium?.copyWith(color: tones.onPhoto)
                  : theme.textTheme.headlineMedium?.copyWith(
                      color: tones.art.champagne,
                    ),
            ),
            if (body != null) ...[
              const SizedBox(height: AppSpace.sm),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: tones.onPhoto,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
