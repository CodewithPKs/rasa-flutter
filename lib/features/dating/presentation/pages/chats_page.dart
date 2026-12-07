import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../domain/entities/dating_entities.dart';
import '../bloc/chats_bloc.dart';
import '../utils/dating_failure_message.dart';
import 'chat_page.dart';

class DatingChatsPage extends StatelessWidget {
  const DatingChatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatsBloc>()..add(const ChatsRequested()),
      child: const SecureScreen(child: _ChatsView()),
    );
  }
}

class _ChatsView extends StatelessWidget {
  const _ChatsView();

  void _openChat(BuildContext context, MatchSummary m) {
    final convo = m.conversationId;
    if (convo == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DatingChatPage(
          conversationId: convo,
          title: m.name,
          otherUserId: m.otherUserId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dating;
    return MultiBlocListener(
      listeners: [
        BlocListener<ChatsBloc, ChatsState>(
          listenWhen: (a, b) =>
              a.openChatTick != b.openChatTick && b.openChat != null,
          listener: (context, state) => _openChat(context, state.openChat!),
        ),
        BlocListener<ChatsBloc, ChatsState>(
          listenWhen: (a, b) => a.noticeTick != b.noticeTick,
          listener: (context, state) {
            final failure = state.failure;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  failure == null
                      ? words.couldNotSend
                      : datingFailureMessage(failure, context.l10n),
                ),
              ),
            );
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          iconTheme: const IconThemeData(color: AppColors.fg),
          title: Text(
            words.chatsTitle,
            style: const TextStyle(
              color: AppColors.fg,
              fontWeight: FontWeight.w700,
            ),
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
                final failure = state.failure;
                return Center(
                  child: Text(
                    failure == null
                        ? words.chatsLoadFailed
                        : datingFailureMessage(failure, context.l10n),
                    style: MelaText.muted(context),
                  ),
                );
              }
              if (state.matches.isEmpty &&
                  state.conversations.isEmpty &&
                  state.likedMe.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      words.noMatchesYet,
                      textAlign: TextAlign.center,
                      style: MelaText.muted(context),
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                color: AppColors.accent,
                onRefresh: () async =>
                    context.read<ChatsBloc>().add(const ChatsRequested()),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                  children: [
                    if (state.likedMe.isNotEmpty) ...[
                      _likesYou(context, state.likedMe),
                      const SizedBox(height: 20),
                    ],
                    if (state.matches.isNotEmpty) ...[
                      Text(
                        words.newMatches,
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
                              onTap: () => _openChat(context, m),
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
                            _conversationRow(context, state, i),
                          ],
                          if (state.conversations.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                words.noConversationsYet,
                                style: MelaText.muted(context),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _conversationRow(BuildContext context, ChatsState state, int i) {
    final c = state.conversations[i];
    final m = state.matchFor(c.id);
    final words = context.l10n.dating;
    final name = m?.name ?? words.chatFallbackName;
    return ListTile(
      key: Key('chats_row_${c.id}'),
      onTap: () => _openChat(
        context,
        m ?? MatchSummary(id: '', conversationId: c.id, name: name),
      ),
      leading: MelaAvatar(
        url: m?.photo,
        initial: name.isEmpty ? '?' : name[0],
        size: 44,
        seed: i,
      ),
      title: Text(
        name,
        style: const TextStyle(
          color: AppColors.fg,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        c.lastText.isEmpty ? words.sayHi : c.lastText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: MelaText.muted(context, size: 12),
      ),
      trailing: c.unread > 0
          ? MelaPill(label: words.newBadge, tone: PillTone.rose)
          : null,
    );
  }

  Widget _likesYou(BuildContext context, List<DiscoverProfile> people) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.dating.likesYou(people.length),
          style: MelaText.muted(context, size: 12),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: people.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final p = people[i];
              return GestureDetector(
                key: Key('likesYou_${p.userId}'),
                onTap: () => _LikerSheet.show(context, p),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      children: [
                        MelaAvatar(
                          url: p.firstPhoto,
                          initial: p.name.isEmpty ? '?' : p.name[0],
                          size: 64,
                          seed: i,
                        ),
                        if (p.superLike)
                          const Positioned(
                            right: 0,
                            bottom: 0,
                            child: Icon(
                              Icons.star_rounded,
                              color: AppColors.accent,
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.name,
                      style: const TextStyle(color: AppColors.fg, fontSize: 12),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A person from "Likes you": like back (it's a match at once) or pass.
class _LikerSheet extends StatelessWidget {
  const _LikerSheet({required this.profile, required this.bloc});
  final DiscoverProfile profile;
  final ChatsBloc bloc;

  static Future<void> show(BuildContext context, DiscoverProfile p) {
    final bloc = context.read<ChatsBloc>();
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (_) => _LikerSheet(profile: p, bloc: bloc),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final words = context.l10n.dating;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 280,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ArtImage(
                url: p.firstPhoto,
                seed: p.name.length,
                icon: Icons.person_rounded,
                overlay: true,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: Text(
                  '${p.name}${p.age != null ? ', ${p.age}' : ''}',
                  style: MelaText.h3(context),
                ),
              ),
              if (p.verified) ...[
                const SizedBox(width: 6),
                const Icon(Icons.verified_rounded, color: AppColors.leaf),
              ],
            ],
          ),
          if (p.photosHidden)
            Text(
              words.photosOnlyAfterMatch(p.name),
              style: MelaText.muted(context, size: 12),
            ),
          if (p.bio.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(p.bio, style: const TextStyle(color: AppColors.fg)),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: MelaButton(
                  key: const Key('liker_pass'),
                  label: words.pass,
                  style: MelaButtonStyle.line,
                  onPressed: () {
                    bloc.add(LikerPassed(p.userId));
                    Navigator.of(context).pop();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MelaButton(
                  key: const Key('liker_like'),
                  label: words.likeBack,
                  onPressed: () {
                    bloc.add(LikeBackPressed(p));
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
