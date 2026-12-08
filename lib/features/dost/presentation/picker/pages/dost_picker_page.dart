import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/page_header.dart';

import '../../../domain/entities/dost_entities.dart';
import '../../bloc/dost_status_bloc.dart';
import '../../chat/pages/dost_chat_page.dart';
import '../../widgets/dost_identity.dart';
import '../widgets/persona_card.dart';

/// "Who do you want to talk to?": a speech bubble per persona, in the
/// server's order. Names, vibes and greetings come from the server, in the app
/// language. Reads the [DostStatusBloc] the home card opened it with.
class DostPickerPage extends StatelessWidget {
  const DostPickerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select((DostStatusBloc b) => b.state.status);
    final theme = Theme.of(context);
    final words = context.l10n.dost;
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: words.name,
            onBack: () => Navigator.of(context).maybePop(),
            trailing: const DostAiTag(),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                top: AppSpace.xs,
                bottom: AppSpace.xxl + MediaQuery.viewPaddingOf(context).bottom,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.page,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          words.pickerTitle,
                          style: theme.textTheme.headlineLarge,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        words.pickerNote,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                if (status.personas.isEmpty)
                  EmptyState(
                    key: const Key('dost_noPersonas'),
                    icon: Icons.bedtime_outlined,
                    title: words.noPersonas,
                    message: words.noPersonasHint,
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.page,
                  ),
                  child: _Personas(status: status),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The first persona across the page, the others two by two.
class _Personas extends StatelessWidget {
  const _Personas({required this.status});

  final DostStatus status;

  @override
  Widget build(BuildContext context) {
    final personas = status.personas;

    Widget card(int i, {bool wide = false}) {
      final p = personas[i];
      return Reveal(
        order: i,
        child: PersonaCard(
          key: Key('dost_persona_${p.id}'),
          persona: p,
          wide: wide,
          tailRight: !wide && i.isEven,
          tone: PersonaTone.values[i % PersonaTone.values.length],
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DostChatPage(persona: p, plus: status.plus),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (personas.isNotEmpty) card(0, wide: true),
        for (var i = 1; i < personas.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: i + 1 == personas.length
                ? card(i, wide: true)
                : IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: card(i)),
                        const SizedBox(width: 10),
                        Expanded(child: card(i + 1)),
                      ],
                    ),
                  ),
          ),
      ],
    );
  }
}
