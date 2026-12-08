import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// One step of the builder: its name, its picture, and whether that part of
/// the profile is there already.
typedef BuilderStepInfo = ({String label, IconData icon, bool filled});

/// The steps on one track. The open one is a marker in fire that carries its
/// name and slides to the next; the others are pictures, ticked when filled.
class StepTrack extends StatelessWidget {
  const StepTrack({
    super.key,
    required this.steps,
    required this.current,
    required this.onStep,
  });

  final List<BuilderStepInfo> steps;
  final int current;
  final ValueChanged<int> onStep;

  /// A step that is not open, as narrow as a thumb allows.
  static const double _closed = 46;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);
    final duration = AppMotion.of(context, AppMotion.page);
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.fullAll,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final open = box.maxWidth - _closed * (steps.length - 1);
          return Stack(
            children: [
              AnimatedPositioned(
                duration: duration,
                curve: AppMotion.curve,
                left: _closed * current,
                top: 0,
                bottom: 0,
                width: open,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: tones.art.fire,
                      borderRadius: AppRadius.fullAll,
                      boxShadow: tones.glow,
                    ),
                  ),
                ),
              ),
              for (final (i, step) in steps.indexed)
                AnimatedPositioned(
                  duration: duration,
                  curve: AppMotion.curve,
                  left: i <= current ? _closed * i : _closed * (i - 1) + open,
                  top: 0,
                  bottom: 0,
                  width: i == current ? open : _closed,
                  child: _Step(
                    key: Key('builder_step_$i'),
                    step: step,
                    selected: i == current,
                    onTap: () => onStep(i),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.step,
    required this.selected,
    required this.onTap,
  });

  final BuilderStepInfo step;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: step.label,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Center(child: selected ? _name(context) : _picture(context)),
      ),
    ),
  );

  Widget _name(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            Icon(step.icon, size: 18, color: ink),
            const SizedBox(width: 6),
            Text(
              step.label,
              style: theme.textTheme.labelLarge?.copyWith(color: ink),
            ),
          ],
        ),
      ),
    );
  }

  Widget _picture(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(
          step.icon,
          size: 21,
          color: step.filled ? tones.accentText : colors.onSurfaceVariant,
        ),
        if (step.filled)
          Positioned(
            right: -7,
            bottom: -5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surfaceContainerLow,
              ),
              child: Icon(
                Icons.check_circle_rounded,
                size: 13,
                color: tones.success,
              ),
            ),
          ),
      ],
    );
  }
}
