import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

enum ExploreSection { forYou, spas, events, stays }

/// "For you · Spas · Events · Stays" in one track, with a pill of fire that
/// slides to the open one.
class ExploreSwitch extends StatelessWidget {
  const ExploreSwitch({
    super.key,
    required this.current,
    required this.onChanged,
  });

  final ExploreSection current;
  final ValueChanged<ExploreSection> onChanged;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.home;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    const sections = ExploreSection.values;

    Widget item(ExploreSection section) {
      final on = section == current;
      final label = switch (section) {
        ExploreSection.forYou => words.forYou,
        ExploreSection.spas => words.spas,
        ExploreSection.events => words.events,
        ExploreSection.stays => words.stays,
      };
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          child: GestureDetector(
            key: Key('explore_${section.name}'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (!on) HapticFeedback.selectionClick();
              onChanged(section);
            },
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: AppMotion.of(context, AppMotion.change),
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: on ? colors.onPrimary : colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                    child: Text(label),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 50,
      margin: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.sm,
      ),
      padding: const EdgeInsets.all(AppSpace.xs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.fullAll,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: Alignment(
              current.index / (sections.length - 1) * 2 - 1,
              0,
            ),
            duration: AppMotion.of(context, AppMotion.page),
            curve: Curves.easeInOutCubic,
            child: FractionallySizedBox(
              widthFactor: 1 / sections.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: tones.art.fire,
                  borderRadius: AppRadius.fullAll,
                  boxShadow: tones.glow,
                ),
              ),
            ),
          ),
          Row(children: [for (final s in sections) item(s)]),
        ],
      ),
    );
  }
}
