import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';

/// "Use my current location" as the one hot card of the page: waves spread
/// from the pin at its end. The pin becomes a spinner while the phone looks.
class LocateCard extends StatelessWidget {
  const LocateCard({
    super.key,
    required this.detecting,
    required this.onTap,
    this.body,
    this.tapKey,
  });

  final bool detecting;
  final VoidCallback onTap;

  /// Why to share it; left out where the user has read it before.
  final String? body;
  final Key? tapKey;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    final body = this.body;
    return PressScale(
      enabled: !detecting,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          enabled: !detecting,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadius.lgAll,
              boxShadow: tones.glow,
            ),
            child: Material(
              color: art.red,
              borderRadius: AppRadius.lgAll,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: tapKey,
                onTap: detecting ? null : onTap,
                child: Ink(
                  decoration: BoxDecoration(gradient: art.fire),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: HeatPattern(
                          color: tones.onPhoto.withValues(alpha: 0.2),
                          focus: const Alignment(0.82, 0),
                          gap: 16,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpace.page,
                          vertical: body == null ? AppSpace.md : AppSpace.page,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.location.useCurrentLocation,
                                    style: text.headlineSmall?.copyWith(
                                      color: tones.onPhoto,
                                    ),
                                  ),
                                  if (body != null) ...[
                                    const SizedBox(height: AppSpace.sm),
                                    Text(
                                      body,
                                      style: text.bodySmall?.copyWith(
                                        color: tones.onPhoto,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpace.lg),
                            Container(
                              width: 52,
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: art.champagne,
                              ),
                              child: detecting
                                  ? SizedBox.square(
                                      dimension: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.6,
                                        color: art.wine,
                                      ),
                                    )
                                  : Icon(
                                      Icons.my_location_rounded,
                                      color: art.wine,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
