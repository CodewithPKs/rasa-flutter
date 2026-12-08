import 'dart:io';

import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

import '../../widgets/viewfinder.dart';

/// The pose to copy, in the camera's frame. Once the selfie is taken it is in
/// the frame and the pose stays above it, to compare.
class PosePanel extends StatelessWidget {
  const PosePanel({super.key, required this.pose, this.photoPath});

  final String pose;
  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final path = photoPath;
    final label = Text(
      pose,
      textAlign: TextAlign.center,
      style: (path == null ? text.displaySmall : text.headlineSmall)?.copyWith(
        color: tones.art.champagne,
      ),
    );
    return WinePanel.rings(
      focus: Alignment.center,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(
              context.l10n.verification.copyThisPose,
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(color: tones.onPhoto),
            ),
            if (path != null) ...[const SizedBox(height: AppSpace.xs), label],
            const SizedBox(height: AppSpace.lg),
            Viewfinder(
              child: path == null
                  ? Container(
                      constraints: const BoxConstraints(
                        minHeight: 240,
                        maxWidth: 260,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(AppSpace.sm),
                      child: label,
                    )
                  : ClipRRect(
                      borderRadius: AppRadius.mdAll,
                      child: SizedBox(
                        width: 240,
                        height: 320,
                        child: Image.file(File(path), fit: BoxFit.cover),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
