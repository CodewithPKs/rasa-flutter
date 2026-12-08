import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';

import '../../../domain/entities/my_profile.dart';
import '../bloc/profile_builder_bloc.dart';
import '../builder_catalogue.dart';
import 'builder_step.dart';
import 'prompt_cards.dart';

/// Step 5: up to three conversation starters, answered.
class PromptsStep extends StatelessWidget {
  const PromptsStep({super.key});

  @override
  Widget build(BuildContext context) {
    final prompts = context.select(
      (ProfileBuilderBloc b) => b.state.draft.prompts,
    );
    final bloc = context.read<ProfileBuilderBloc>();
    final available = kPrompts
        .where((q) => !prompts.any((p) => p.question == q))
        .toList();
    final words = context.l10n.profile;
    final theme = Theme.of(context);
    return BuilderStep(
      title: words.promptsTitle,
      hint: words.promptsHint(MyProfile.maxPrompts),
      children: [
        for (final (i, p) in prompts.indexed)
          Padding(
            key: ValueKey(p.question),
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: Reveal(
              child: AnswerCard(
                question: promptLabel(words, p.question),
                answer: p.answer,
                onChanged: (v) => bloc.add(BuilderPromptAnswered(i, v)),
                onRemove: () => bloc.add(BuilderPromptRemoved(i)),
              ),
            ),
          ),
        if (prompts.length < MyProfile.maxPrompts) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: Text(
              words.pickPrompt,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (var i = 0; i < available.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    for (final (j, q) in available.skip(i).take(2).indexed)
                      Expanded(
                        child: Reveal(
                          key: ValueKey(q),
                          order: i + j,
                          child: QuestionCard(
                            label: promptLabel(words, q),
                            // Two colours, like a chessboard.
                            dark: (i ~/ 2 + j).isEven,
                            onTap: () => bloc.add(BuilderPromptPicked(q)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}
