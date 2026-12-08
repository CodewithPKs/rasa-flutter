import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_tones.dart';
import 'art/heat_pattern.dart';
import 'motion/press_scale.dart';

/// A wide invitation in wine (or, [hot], in fire) with waves spreading from a
/// round badge at its end. One per screen.
class HeatBanner extends StatelessWidget {
  const HeatBanner({
    super.key,
    required this.title,
    required this.body,
    required this.onTap,
    this.icon,
    this.badge,
    this.hot = false,
    this.tapKey,
  });

  final String title;
  final String body;
  final VoidCallback onTap;

  /// In the round badge.
  final IconData? icon;

  /// Instead of the badge, e.g. a `RasaMark`.
  final Widget? badge;
  final bool hot;
  final Key? tapKey;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    return PressScale(
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadius.lgAll,
              boxShadow: hot ? tones.glow : tones.lifted,
            ),
            child: Material(
              color: art.wine,
              borderRadius: AppRadius.lgAll,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: tapKey,
                onTap: onTap,
                child: Ink(
                  decoration: hot ? BoxDecoration(gradient: art.fire) : null,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: HeatPattern(
                          color: hot
                              ? tones.onPhoto.withValues(alpha: 0.2)
                              : art.pink.withValues(alpha: 0.45),
                          focus: const Alignment(0.8, 0),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpace.page),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: text.headlineSmall?.copyWith(
                                      color: hot
                                          ? tones.onPhoto
                                          : art.champagne,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpace.xs),
                                  Text(
                                    body,
                                    style: text.bodySmall?.copyWith(
                                      color: tones.onPhoto,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpace.lg),
                            badge ??
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: hot ? null : art.fire,
                                    color: hot ? art.champagne : null,
                                  ),
                                  child: Icon(
                                    icon,
                                    color: hot ? art.wine : tones.onPhoto,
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
