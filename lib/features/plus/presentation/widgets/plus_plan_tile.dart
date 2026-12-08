import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/core/widgets/ticket_border.dart';

import '../../domain/entities/plus_entities.dart';
import '../utils/plus_price.dart';

/// One plan as a membership pass: how long on the stub, then its name, its
/// full price and what that makes per month. The chosen one fills with fire.
class PlusPlanTile extends StatelessWidget {
  const PlusPlanTile({
    super.key,
    required this.plan,
    required this.selected,
    required this.onTap,
    this.saving = 0,
  });

  final PlusPlan plan;
  final bool selected;
  final VoidCallback onTap;

  /// Percent cheaper per month than the dearest plan; 0 says nothing.
  final int saving;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    final motion = AppMotion.of(context, AppMotion.change);
    final stub = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: 1.2).scale(82);
    return PressScale(
      child: MergeSemantics(
        child: Semantics(
          button: true,
          inMutuallyExclusiveGroup: true,
          checked: selected,
          child: AnimatedScale(
            scale: selected ? 1 : 0.97,
            duration: motion,
            curve: AppMotion.curve,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: TicketBorder(stub: stub),
                shadows: selected ? tones.glow : tones.lifted,
              ),
              child: Material(
                color: colors.surfaceContainerLow,
                shape: TicketBorder(
                  stub: stub,
                  side: BorderSide(color: colors.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: AnimatedOpacity(
                          opacity: selected ? 1 : 0,
                          duration: motion,
                          child: DecoratedBox(
                            decoration: BoxDecoration(gradient: art.fire),
                            child: HeatPattern(
                              color: tones.onPhoto.withValues(alpha: 0.18),
                              focus: const Alignment(0.9, 0.2),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: stub,
                        child: _Stub(days: plan.days),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          stub + AppSpace.lg,
                          AppSpace.md,
                          14,
                          AppSpace.md,
                        ),
                        child: _facts(context),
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

  Widget _facts(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    const figures = [FontFeature.tabularFigures()];
    final words = context.l10n.plus;
    final ink = selected ? tones.onPhoto : theme.colorScheme.onSurface;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: selected ? tones.onPhoto : theme.colorScheme.onSurfaceVariant,
      fontFeatures: figures,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 66),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan.label, style: muted),
                Wrap(
                  spacing: AppSpace.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      plusPrice(plan.priceMinor),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 25,
                        height: 1.3,
                        color: ink,
                        fontFeatures: figures,
                      ),
                    ),
                    if (saving > 0) PhotoTag(label: words.saving(saving)),
                  ],
                ),
                Text(
                  words.perMonth(plusPrice(plusPerMonth(plan))),
                  style: muted,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Icon(
            selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 26,
            color: selected ? tones.art.champagne : tones.accentText,
          ),
        ],
      ),
    );
  }
}

/// "12 months" on wine.
class _Stub extends StatelessWidget {
  const _Stub({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final art = AppTones.of(context).art;
    final words = context.l10n.plus;
    final months = (days / 30.4).round();
    final (count, unit) = months < 1
        ? (days, words.daysUnit(days))
        : (months, words.monthsUnit(months));
    return ColoredBox(
      color: art.wine,
      child: Stack(
        children: [
          Positioned.fill(
            child: HeatPattern(
              color: art.pink.withValues(alpha: 0.4),
              focus: Alignment.bottomLeft,
              gap: 12,
            ),
          ),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$count',
                    style: text.displayMedium?.copyWith(
                      height: 1.05,
                      color: art.champagne,
                      fontFeatures: const [FontFeature.liningFigures()],
                    ),
                  ),
                  Text(
                    unit,
                    style: text.labelMedium?.copyWith(color: art.champagne),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
