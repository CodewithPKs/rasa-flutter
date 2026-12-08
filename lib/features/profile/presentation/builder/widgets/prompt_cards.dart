import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';

/// A conversation card lying face up: pick it to answer it.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.label,
    required this.dark,
    required this.onTap,
  });

  final String label;

  /// In wine instead of the quiet pink.
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    return PressScale(
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: Material(
            color: dark ? art.wine : colors.surfaceContainerHighest,
            borderRadius: AppRadius.mdAll,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: HeatPattern(
                      color: dark
                          ? art.pink.withValues(alpha: 0.34)
                          : tones.accentText.withValues(alpha: 0.16),
                      focus: const Alignment(0.8, 0.8),
                      gap: 14,
                      lips: 44,
                    ),
                  ),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: art.fire,
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 20,
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 46),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        label,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 18,
                          height: 1.2,
                          color: dark ? art.champagne : null,
                        ),
                      ),
                    ),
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

/// A picked card: the question on its wine top, your answer under it.
class AnswerCard extends StatelessWidget {
  const AnswerCard({
    super.key,
    required this.question,
    required this.answer,
    required this.onChanged,
    required this.onRemove,
  });

  final String question;

  /// What the field starts with.
  final String answer;
  final ValueChanged<String> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.profile;
    final tones = AppTones.of(context);
    final art = tones.art;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: art.wine,
            child: Stack(
              children: [
                Positioned.fill(
                  child: HeatPattern(
                    color: art.pink.withValues(alpha: 0.34),
                    focus: const Alignment(0.9, 0),
                    gap: 14,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          question,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontSize: 19, color: art.champagne),
                        ),
                      ),
                      IconButton(
                        tooltip: words.removePrompt,
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: tones.onPhoto,
                        ),
                        onPressed: onRemove,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child:
                UniversalFormField(
                  fieldType: UFFType.text,
                  label: '',
                  initialValue: answer,
                  onChanged: (v) => onChanged((v ?? '').toString()),
                ).build(
                  textInputConfig: TextInputConfig(
                    hintText: words.answerHint,
                    maxLength: 280,
                    minLines: 1,
                    maxLines: 3,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
