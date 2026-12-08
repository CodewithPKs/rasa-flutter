import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/art/deco_pattern.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';

import '../../../domain/entities/spa_detail.dart';
import '../therapist_portrait.dart';

/// Which therapists the customer prefers: a doorway with the faces it stands
/// for, over its name. Picked, it is framed and labelled in fire.
class TherapistPick extends StatelessWidget {
  const TherapistPick({
    super.key,
    required this.label,
    required this.icon,
    required this.faces,
    required this.selected,
    required this.onTap,
  });

  final String label;

  /// When the spa listed nobody like this.
  final IconData icon;
  final List<Therapist> faces;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final art = tones.art;
    final quick = AppMotion.of(context, AppMotion.change);
    return PressScale(
      child: Semantics(
        button: true,
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: LayoutBuilder(
            builder: (context, box) {
              final width = box.maxWidth;
              return Column(
                children: [
                  AnimatedContainer(
                    duration: quick,
                    curve: AppMotion.curve,
                    height: width * 1.22,
                    padding: EdgeInsets.all(selected ? 4 : 0),
                    decoration: BoxDecoration(
                      gradient: art.fire,
                      borderRadius: ArchFrame.radiusFor(width),
                      boxShadow: selected ? tones.glow : tones.lifted,
                    ),
                    child: ArchFrame(width: width, child: _faces(art)),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  _name(context, quick),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _faces(HeatColors art) {
    final shown = faces.take(2).toList();
    if (shown.isEmpty) {
      return ColoredBox(
        color: art.wine,
        child: Stack(
          alignment: Alignment.center,
          children: [
            DecoPattern(
              color: art.champagne.withValues(alpha: 0.16),
              radius: 16,
            ),
            Icon(icon, size: 44, color: art.champagne),
          ],
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final t in shown)
          Expanded(
            child: TherapistPortrait(
              therapist: t,
              letter: shown.length == 1 ? 54 : 38,
              letterAt: Alignment.center,
            ),
          ),
      ],
    );
  }

  Widget _name(BuildContext context, Duration quick) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AnimatedContainer(
      duration: quick,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? colors.primary : colors.primary.withValues(alpha: 0),
        borderRadius: AppRadius.fullAll,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            if (selected) ...[
              Icon(Icons.check_rounded, size: 16, color: colors.onPrimary),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected ? colors.onPrimary : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
