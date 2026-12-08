import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_language.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/sheets/app_picker_sheet.dart';

import '../bloc/language_bloc.dart';

/// Picks the app's language: English (the default) or Hinglish, as two people
/// asking the same thing in a chat. The switch applies at once, on every
/// screen, and is saved on this phone. Needs the app-wide [LanguageBloc]
/// above it.
class LanguageSheet extends StatelessWidget {
  const LanguageSheet({super.key});

  static Key optionKey(AppLanguage language) =>
      Key('languageSheet_${language.code}');

  static Future<void> show(BuildContext context) =>
      AppPickerSheet.show<void>(context, builder: (_) => const LanguageSheet());

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.languagePicker;
    final current = context.l10n.language;

    return AppPickerSheet(
      title: words.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpace.md,
        children: [
          for (final (i, language) in AppLanguage.values.indexed)
            Reveal(
              order: i,
              child: Padding(
                // One from the left, one from the right.
                padding: i.isEven
                    ? const EdgeInsets.only(right: 40)
                    : const EdgeInsets.only(left: 40),
                child: _Bubble(
                  key: optionKey(language),
                  name: words.nameOf(language),
                  sample: words.sampleOf(language),
                  mine: i.isOdd,
                  selected: language == current,
                  onTap: () {
                    context.read<LanguageBloc>().add(LanguageChanged(language));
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

class _Bubble extends StatelessWidget {
  const _Bubble({
    super.key,
    required this.name,
    required this.sample,
    required this.mine,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String sample;

  /// Its tail is on the right.
  final bool mine;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    const round = Radius.circular(AppRadius.lg);
    const tail = Radius.circular(4);
    final shape = BorderRadius.only(
      topLeft: round,
      topRight: round,
      bottomLeft: mine ? round : tail,
      bottomRight: mine ? tail : round,
    );
    final ink = selected ? colors.onPrimary : colors.onSurface;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '$name. $sample',
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        child: Material(
          color: colors.surfaceContainerHigh,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Ink(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.page,
                AppSpace.lg,
                AppSpace.lg,
                AppSpace.lg,
              ),
              decoration: BoxDecoration(
                gradient: selected ? tones.art.fire : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: selected ? ink : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sample,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: selected ? ink : colors.outline,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
