import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_language.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/widgets/sheets/app_picker_sheet.dart';
import 'package:rasa/core/widgets/sheets/option_tile.dart';

import '../bloc/language_bloc.dart';

/// Picks the app's language: English (the default) or Hinglish, each with a
/// sample line. The switch applies at once, on every screen, and is saved
/// on this phone. Needs the app-wide [LanguageBloc] above it.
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
      icon: Icons.translate_rounded,
      child: Column(
        children: [
          for (final language in AppLanguage.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OptionTile(
                key: optionKey(language),
                label: words.nameOf(language),
                subtitle: words.sampleOf(language),
                selected: language == current,
                onTap: () {
                  context.read<LanguageBloc>().add(LanguageChanged(language));
                  Navigator.of(context).pop();
                },
              ),
            ),
        ],
      ),
    );
  }
}
