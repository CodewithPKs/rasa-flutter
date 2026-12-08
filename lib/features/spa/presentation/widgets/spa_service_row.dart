import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:rasa/core/widgets/art/deco_pattern.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';

import '../../domain/entities/spa_detail.dart';
import '../utils/spa_format.dart';
import 'rich/service_icons.dart';

/// One treatment of the spa's menu: how long it takes on a wine stub, then
/// its name, what it is and its price before GST. A tap books it.
class SpaServiceRow extends StatelessWidget {
  const SpaServiceRow({super.key, required this.service, required this.onTap});

  final SpaService service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final about = service.description.trim();
    return PressScale(
      enabled: onTap != null,
      child: Semantics(
        button: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            boxShadow: tones.lifted,
          ),
          child: Material(
            color: colors.surfaceContainerLow,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.mdAll,
              side: BorderSide(color: colors.outlineVariant),
            ),
            child: InkWell(
              onTap: onTap,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: MediaQuery.textScalerOf(context).scale(68),
                      child: _Stub(service: service),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service.name,
                              style: theme.textTheme.titleMedium,
                            ),
                            if (about.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                about,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpace.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: SpaPrice(
                                    service.priceMinor,
                                    color: tones.accentText,
                                  ),
                                ),
                                const FireTile(
                                  icon: Icons.arrow_forward_rounded,
                                  size: 32,
                                  round: true,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A large price in the display font.
class SpaPrice extends StatelessWidget {
  const SpaPrice(this.minor, {super.key, this.color, this.large = false});

  final int minor;
  final Color? color;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Text(
      inr(minor),
      style: (large ? text.displaySmall : text.headlineSmall)?.copyWith(
        color: color,
        fontFeatures: const [FontFeature.liningFigures()],
      ),
    );
  }
}

class _Stub extends StatelessWidget {
  const _Stub({required this.service});

  final SpaService service;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final champagne = tones.art.champagne;
    return ColoredBox(
      color: tones.art.wine,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoPattern(
              color: champagne.withValues(alpha: 0.14),
              radius: 17,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(serviceIcon(service), size: 26, color: champagne),
              const SizedBox(height: 6),
              Text(
                context.l10n.spa.minutes(service.durationMin),
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: tones.onPhoto),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
