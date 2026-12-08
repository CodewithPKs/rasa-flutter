import 'dart:io';

import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// The ID as a card that fills in while the form does: its kind, its last
/// four characters and the photo. It shows only what Relaxxify keeps or
/// checks. Decoration: a screen reader reads the fields instead.
class IdCardPreview extends StatelessWidget {
  const IdCardPreview({super.key, this.kind, this.last4 = '', this.photoPath});

  /// Null until one is picked.
  final String? kind;
  final String last4;
  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    final path = photoPath;
    final kind = this.kind;

    Widget bar(double width) => Container(
      width: width,
      height: 10,
      decoration: BoxDecoration(
        color: art.champagne.withValues(alpha: 0.3),
        borderRadius: AppRadius.fullAll,
      ),
    );

    return ExcludeSemantics(
      child: WinePanel.rings(
        focus: const Alignment(1, -1),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: AppRadius.smAll,
              child: SizedBox(
                width: 84,
                height: 104,
                child: path != null && !path.endsWith('.pdf')
                    ? Image.file(File(path), fit: BoxFit.cover)
                    : ColoredBox(
                        color: art.night,
                        child: Icon(
                          Icons.badge_outlined,
                          size: 36,
                          color: art.champagne,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: AppSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (kind == null) ...[
                    bar(120),
                    const SizedBox(height: AppSpace.sm),
                    bar(72),
                  ] else
                    Text(
                      kind,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(color: tones.onPhoto),
                    ),
                  const SizedBox(height: AppSpace.lg),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '•••• •••• ${last4.toUpperCase().padRight(4, '•')}',
                      style: text.titleLarge?.copyWith(
                        color: art.champagne,
                        letterSpacing: 2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
