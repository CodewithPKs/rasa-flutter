import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../../domain/entities/dost_entities.dart';
import '../../bloc/dost_status_bloc.dart';
import '../../chat/pages/dost_chat_page.dart';

/// "Who do you want to talk to?": one card per persona, in the server's
/// order. Names, vibes and greetings come from the server, in the app
/// language. Reads the [DostStatusBloc] the home card opened it with.
class DostPickerPage extends StatelessWidget {
  const DostPickerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select((DostStatusBloc b) => b.state.status);
    final words = context.l10n.dost;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.fg),
        title: Text(
          words.pickerTitle,
          style: const TextStyle(
            color: AppColors.fg,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: MelaBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
          children: [
            Text(words.pickerNote, style: MelaText.muted(context)),
            const SizedBox(height: 14),
            if (status.personas.isEmpty)
              MelaCard(
                key: const Key('dost_noPersonas'),
                padding: const EdgeInsets.all(16),
                child: Text(words.noPersonas, style: MelaText.muted(context)),
              ),
            for (var i = 0; i < status.personas.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _PersonaCard(
                  persona: status.personas[i],
                  seed: i,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DostChatPage(
                        persona: status.personas[i],
                        plus: status.plus,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PersonaCard extends StatelessWidget {
  const _PersonaCard({
    required this.persona,
    required this.seed,
    required this.onTap,
  });

  final DostPersona persona;
  final int seed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = persona;
    return MelaCard(
      key: Key('dost_persona_${p.id}'),
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          MelaAvatar(initial: p.name, size: 48, seed: seed),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.vibe.isEmpty ? p.name : '${p.name} · ${p.vibe}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                if (p.greeting.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    p.greeting,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MelaText.muted(context),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}
