import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../bloc/chats_bloc.dart';
import 'chat_page.dart';

class DatingChatsPage extends StatelessWidget {
  const DatingChatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatsBloc>()..add(const ChatsRequested()),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: const Text(
            'Chats',
            style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w700),
          ),
        ),
        body: MelaBackground(
          child: BlocBuilder<ChatsBloc, ChatsState>(
            builder: (context, state) {
              if (state.status == ChatsStatus.loading ||
                  state.status == ChatsStatus.initial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                );
              }
              if (state.status == ChatsStatus.failure) {
                return Center(
                  child: Text(
                    state.failure?.message ?? 'Could not load chats',
                    style: MelaText.muted(context),
                  ),
                );
              }
              if (state.matches.isEmpty && state.conversations.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No matches yet. Keep swiping in Discover 💘',
                      textAlign: TextAlign.center,
                      style: MelaText.muted(context),
                    ),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                children: [
                  if (state.matches.isNotEmpty) ...[
                    Text(
                      'NEW MATCHES',
                      style: MelaText.muted(context, size: 12),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 86,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.matches.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (_, i) {
                          final m = state.matches[i];
                          return GestureDetector(
                            onTap: m.conversationId == null
                                ? null
                                : () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => DatingChatPage(
                                        conversationId: m.conversationId!,
                                        title: m.name,
                                      ),
                                    ),
                                  ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MelaAvatar(
                                  url: m.photo,
                                  initial: m.name.isEmpty ? '?' : m.name[0],
                                  size: 60,
                                  seed: i,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  m.name,
                                  style: const TextStyle(
                                    color: AppColors.fg,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  MelaCard(
                    child: Column(
                      children: [
                        for (
                          var i = 0;
                          i < state.conversations.length;
                          i++
                        ) ...[
                          if (i != 0)
                            const Divider(height: 1, color: AppColors.line),
                          ListTile(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => DatingChatPage(
                                  conversationId: state.conversations[i].id,
                                  title: 'Chat',
                                ),
                              ),
                            ),
                            leading: const CircleAvatar(
                              backgroundColor: AppColors.accentSoft,
                              child: Icon(
                                Icons.person_rounded,
                                color: AppColors.accent,
                              ),
                            ),
                            title: Text(
                              state.conversations[i].lastText.isEmpty
                                  ? 'Say hi 👋'
                                  : state.conversations[i].lastText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.fg),
                            ),
                            trailing: state.conversations[i].unread > 0
                                ? const MelaPill(
                                    label: 'New',
                                    tone: PillTone.rose,
                                  )
                                : null,
                          ),
                        ],
                        if (state.conversations.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'No conversations yet.',
                              style: MelaText.muted(context),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
