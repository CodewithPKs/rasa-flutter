import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/art/heat_art.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/search/app_search_bar.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../../domain/entities/dating_entities.dart';
import '../bloc/chats_bloc.dart';
import '../utils/dating_failure_message.dart';
import '../widgets/chats_skeleton.dart';
import '../widgets/conversation_tile.dart';
import '../widgets/liker_sheet.dart';
import '../widgets/portrait_strip.dart';
import 'chat_page.dart';

/// Messages: who likes me, new matches, then the conversations. A page of its
/// own, or the Messages tab with [showBack] false.
class DatingChatsPage extends StatelessWidget {
  const DatingChatsPage({
    super.key,
    this.showBack = true,
    this.top,
    this.active = true,
    this.onDiscover,
  });

  final bool showBack;

  /// Shown above the list in every state, e.g. the way in to Rasa Dost.
  final Widget? top;

  /// False while this is a tab that isn't showing: screenshots are then
  /// allowed again. Turning true looks for new messages.
  final bool active;

  /// Offers Discover when there is nobody here yet.
  final VoidCallback? onDiscover;

  @override
  Widget build(BuildContext context) {
    // The website leaves matches and messages to the phone app.
    if (context.inBrowser) {
      return showBack
          ? const AppOnlyPage(feature: AppOnly.chats)
          : _WebMessagesTab(top: top);
    }
    return BlocProvider(
      create: (_) => sl<ChatsBloc>()..add(const ChatsRequested()),
      child: SecureScreen(
        active: active,
        child: _ChatsView(
          showBack: showBack,
          top: top,
          active: active,
          onDiscover: onDiscover,
        ),
      ),
    );
  }
}

class _ChatsView extends StatefulWidget {
  const _ChatsView({
    required this.showBack,
    required this.top,
    required this.active,
    required this.onDiscover,
  });

  final bool showBack;
  final Widget? top;
  final bool active;
  final VoidCallback? onDiscover;

  @override
  State<_ChatsView> createState() => _ChatsViewState();
}

class _ChatsViewState extends State<_ChatsView> {
  /// From this many chats on, a search box is worth its space.
  static const _searchFrom = 5;
  static const _arriving = 6;

  String _query = '';

  @override
  void didUpdateWidget(_ChatsView old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      context.read<ChatsBloc>().add(const ChatsRequested(quiet: true));
    }
  }

  Future<void> _openChat(MatchSummary m) async {
    final convo = m.conversationId;
    if (convo == null) return;
    final bloc = context.read<ChatsBloc>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DatingChatPage(
          conversationId: convo,
          title: m.name,
          otherUserId: m.otherUserId,
          photo: m.photo,
        ),
      ),
    );
    // What was read or written there shows here.
    if (!bloc.isClosed) bloc.add(const ChatsRequested(quiet: true));
  }

  Future<void> _refresh() async {
    final bloc = context.read<ChatsBloc>()..add(const ChatsRequested());
    await bloc.stream.firstWhere(
      (s) => !s.refreshing,
      orElse: () => bloc.state,
    );
  }

  void _showFailure(BuildContext context, ChatsState state) {
    final failure = state.failure;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null
              ? context.l10n.dating.couldNotSend
              : datingFailureMessage(failure, context.l10n),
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
          listener: (_, state) => _openChat(state.openChat!),
        ),
        BlocListener<ChatsBloc, ChatsState>(
          listenWhen: (a, b) => a.noticeTick != b.noticeTick,
          listener: _showFailure,
        ),
      ],
      child: Scaffold(
        // As a tab it lies on the shell's aura.
        backgroundColor: widget.showBack
            ? null
            : Theme.of(context).colorScheme.surface.withValues(alpha: 0),
        body: Column(
          children: [
            if (widget.showBack)
              PageHeader(
                title: words.chatsTitle,
                onBack: () => Navigator.of(context).maybePop(),
              ),
            Expanded(
              child: SafeArea(
                top: !widget.showBack,
                bottom: false,
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: BlocBuilder<ChatsBloc, ChatsState>(builder: _scroll),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scroll(BuildContext context, ChatsState state) {
    final top = widget.top;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (!widget.showBack)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              AppSpace.sm,
              AppSpace.page,
              AppSpace.md,
            ),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                header: true,
                child: Text(
                  context.l10n.dating.chatsTitle,
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
            ),
          ),
        if (top != null)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
            sliver: SliverToBoxAdapter(child: top),
          ),
        ..._content(context, state),
        SliverToBoxAdapter(
          child: SizedBox(
            height: widget.showBack
                ? AppSpace.xl + MediaQuery.viewPaddingOf(context).bottom
                : AppSpace.tabBottom,
          ),
        ),
      ],
    );
  }

  List<Widget> _content(BuildContext context, ChatsState state) {
    final words = context.l10n.dating;
    switch (state.status) {
      case ChatsStatus.initial || ChatsStatus.loading:
        return const [SliverToBoxAdapter(child: ChatsSkeleton())];
      case ChatsStatus.failure:
        final failure = state.failure;
        return [
          SliverPadding(
            padding: const EdgeInsets.only(top: AppSpace.section),
            sliver: SliverToBoxAdapter(
              child: ReloadWidget(
                errorMessage: failure == null
                    ? words.chatsLoadFailed
                    : datingFailureMessage(failure, context.l10n),
                onReload: () =>
                    context.read<ChatsBloc>().add(const ChatsRequested()),
              ),
            ),
          ),
        ];
      case ChatsStatus.ready:
        break;
    }
    if (state.matches.isEmpty &&
        state.conversations.isEmpty &&
        state.likedMe.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: EmptyState(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              AppSpace.sm,
              AppSpace.page,
              AppSpace.xl,
            ),
            art: HeatScene.kiss,
            title: words.noMatchesYet,
            message: words.noMatchesHint,
            actionKey: const Key('chats_discover'),
            actionLabel: widget.onDiscover == null ? null : words.openDiscover,
            onAction: widget.onDiscover,
          ),
        ),
      ];
    }

    String nameOf(DatingConversation c) =>
        state.matchFor(c.id)?.name ?? words.chatFallbackName;
    final canSearch = state.conversations.length >= _searchFrom;
    final query = canSearch ? _query.trim().toLowerCase() : '';
    final searching = query.isNotEmpty;
    final rows = searching
        ? [
            for (final c in state.conversations)
              if (nameOf(c).toLowerCase().contains(query)) c,
          ]
        : state.activeConversations;
    final newMatches = state.newMatches;

    Widget row(DatingConversation c) {
      final name = nameOf(c);
      final m = state.matchFor(c.id);
      return ConversationTile(
        key: Key('chats_row_${c.id}'),
        name: name,
        photo: m?.photo,
        lastText: c.lastText,
        unread: c.unread,
        onTap: () => _openChat(
          m ?? MatchSummary(id: '', conversationId: c.id, name: name),
        ),
      );
    }

    return [
      if (canSearch)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.page,
            0,
            AppSpace.page,
            AppSpace.lg,
          ),
          sliver: SliverToBoxAdapter(
            child: KeyedSubtree(
              key: const Key('chats_search'),
              child: AppSearchBar(
                hintText: words.searchChats,
                initialValue: _query,
                onChanged: (q) => setState(() => _query = q),
              ),
            ),
          ),
        ),
      if (!searching && state.likedMe.isNotEmpty)
        SliverToBoxAdapter(
          child: PortraitStrip(
            title: words.likesYou(state.likedMe.length),
            people: [
              for (final p in state.likedMe)
                Portrait(
                  key: Key('likesYou_${p.userId}'),
                  name: p.name,
                  photo: p.firstPhoto,
                  badge: p.superLike ? Icons.star_rounded : null,
                  semanticsLabel: p.superLike
                      ? words.superLikedYou(p.name)
                      : null,
                  onTap: () => LikerSheet.show(context, p),
                ),
            ],
          ),
        ),
      if (!searching && newMatches.isNotEmpty)
        SliverToBoxAdapter(
          child: PortraitStrip(
            title: words.newMatches,
            height: RingPortrait.heightFor(context),
            people: [
              for (final m in newMatches)
                RingPortrait(
                  key: Key('chats_match_${m.id}'),
                  name: m.name,
                  photo: m.photo,
                  onTap: () => _openChat(m),
                ),
            ],
          ),
        ),
      if (rows.isEmpty)
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.page,
            vertical: AppSpace.lg,
          ),
          sliver: SliverToBoxAdapter(
            child: Text(
              searching ? words.nobodyByThatName : words.noConversationsYet,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      // The first rows arrive one after the other and stay built, so they don't
      // do it again on the way back up.
      SliverToBoxAdapter(
        child: Column(
          children: [
            for (final (i, c) in rows.take(_arriving).indexed)
              Reveal(key: ValueKey(c.id), order: i, child: row(c)),
          ],
        ),
      ),
      SliverList.builder(
        itemCount: max(0, rows.length - _arriving),
        itemBuilder: (_, i) => row(rows[i + _arriving]),
      ),
    ];
  }
}

/// The Messages tab on the website: the way in to Dost ([top]) and a word
/// about where the chats are.
class _WebMessagesTab extends StatelessWidget {
  const _WebMessagesTab({required this.top});

  final Widget? top;

  @override
  Widget build(BuildContext context) {
    final top = this.top;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.tabBottom),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.page,
            AppSpace.sm,
            AppSpace.page,
            AppSpace.md,
          ),
          child: Semantics(
            header: true,
            child: Text(
              context.l10n.dating.chatsTitle,
              style: Theme.of(context).textTheme.displayMedium,
            ),
          ),
        ),
        if (top != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
            child: top,
          ),
        const AppOnlyPanel(feature: AppOnly.chats),
      ],
    );
  }
}
