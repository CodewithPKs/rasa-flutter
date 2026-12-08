import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/sheets/app_picker_sheet.dart';

import '../../domain/entities/app_appearance.dart';
import '../bloc/appearance_bloc.dart';
import 'look_preview.dart';

/// Picks the app's look from three small pictures of it. It applies at once
/// and is saved on this phone. Needs the app-wide [AppearanceBloc] above it.
class AppearanceSheet extends StatelessWidget {
  const AppearanceSheet({super.key});

  static Key optionKey(AppAppearance a) => Key('appearanceSheet_${a.code}');

  static Future<void> show(BuildContext context) => AppPickerSheet.show<void>(
    context,
    builder: (_) => const AppearanceSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.appearance;
    final current = context.select((AppearanceBloc b) => b.state.appearance);

    return AppPickerSheet(
      title: words.title,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.md,
        children: [
          for (final (i, a) in AppAppearance.values.indexed)
            Expanded(
              child: Reveal(
                order: i,
                child: _Look(
                  key: optionKey(a),
                  look: a,
                  label: words.nameOf(a.code),
                  selected: a == current,
                  onTap: () {
                    context.read<AppearanceBloc>().add(AppearanceChanged(a));
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Look extends StatelessWidget {
  const _Look({
    super.key,
    required this.look,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppAppearance look;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: 0.58,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    gradient: selected ? tones.art.fire : null,
                    color: selected ? null : colors.outlineVariant,
                    borderRadius: BorderRadius.circular(AppRadius.md + 4),
                    boxShadow: selected ? tones.glow : null,
                  ),
                  child: ClipRRect(
                    borderRadius: AppRadius.mdAll,
                    child: LookPreview(look: look),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.md),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                size: 22,
                color: selected ? tones.accentText : colors.outline,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
