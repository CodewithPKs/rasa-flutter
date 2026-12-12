import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_avatar.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/safety/domain/entities/safety_entities.dart';
import 'package:rasa/features/safety/presentation/safety_actions/widgets/safety_actions_sheet.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../bloc/chat_bloc.dart';
import '../utils/dating_failure_message.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_intro.dart';
import '../widgets/chats_skeleton.dart';

class DatingChatPage extends StatelessWidget {
  const DatingChatPage({
    super.key,
    required this.conversationId,
    required this.title,
    this.otherUserId = '',
    this.photo,
  });
  final String conversationId;
  final String title;

  /// The other person — needed to report or block them from here.
  final String otherUserId;
  final String? photo;

  @override
  Widget build(BuildContext context) {
    // The website leaves this to the phone app.
    if (context.inBrowser) return const AppOnlyPage(feature: AppOnly.chats);
    final myId = context.read<AuthBloc>().state.user?.id ?? '';
    return BlocProvider(
      create: (_) =>
          sl<ChatBloc>()
            ..add(ChatOpened(conversationId: conversationId, myUserId: myId)),
      child: SecureScreen(
        child: _ChatView(
          title: title,
          otherUserId: otherUserId,
          conversationId: conversationId,
          photo: photo,
        ),
      ),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView({
    required this.title,
    required this.otherUserId,
    required this.conversationId,
    required this.photo,
  });
  final String title;
  final String otherUserId;
  final String conversationId;
  final String? photo;
  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  static const _refreshEvery = Duration(seconds: 5);

  final _controller = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  late final AppLifecycleListener _lifecycle;

  /// Looks for new messages; null while the app is in the background.
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (_refresh != null) return;
        _lookForNew();
        _startRefreshing();
      },
      onHide: _stopRefreshing,
    );
    _startRefreshing();
  }

  @override
  void dispose() {
    _stopRefreshing();
    _lifecycle.dispose();
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _startRefreshing() =>
      _refresh = Timer.periodic(_refreshEvery, (_) => _lookForNew());

  void _stopRefreshing() {
    _refresh?.cancel();
    _refresh = null;
  }

  void _lookForNew() => context.read<ChatBloc>().add(const ChatRefreshed());

  void _send() {
    final t = _controller.text.trim();
    if (t.isEmpty) return;
    context.read<ChatBloc>().add(ChatMessageSent(t));
    _controller.clear();
    // Back to the newest message, which is at offset 0.
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _useStarter(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _focus.requestFocus();
  }

  Future<void> _openSafety() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final words = context.l10n.dating;
    final outcome = await SafetyActionsSheet.show(
      context,
      targetUserId: widget.otherUserId,
      targetName: widget.title,
      reportContext: ReportContext.chat,
      contextId: widget.conversationId,
    );
    if (outcome == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          outcome.reported ? words.reported : words.blocked(widget.title),
        ),
      ),
    );
    // A blocked chat is closed — leave it.
    if (outcome.blocked && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChatBloc, ChatState>(
      listenWhen: (a, b) => a.failTick != b.failTick && b.failure != null,
      listener: (context, s) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(datingFailureMessage(s.failure!, context.l10n))),
      ),
      child: Scaffold(
        body: Column(
          children: [
            PageHeader(
              title: widget.title,
              onBack: () => Navigator.of(context).maybePop(),
              trailing: _headerEnd(context),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: HeatPattern(
                      color: AppTones.of(
                        context,
                      ).art.pink.withValues(alpha: 0.12),
                      focus: const Alignment(-0.9, 1),
                      gap: 26,
                      lips: 130,
                    ),
                  ),
                  BlocBuilder<ChatBloc, ChatState>(
                    buildWhen: (a, b) =>
                        a.status != b.status || a.messages != b.messages,
                    builder: _thread,
                  ),
                ],
              ),
            ),
            ChatComposer(
              controller: _controller,
              focusNode: _focus,
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerEnd(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: HeatRing(
          value: 1,
          size: 48,
          stroke: 2.5,
          gap: 2,
          child: AppAvatar(name: widget.title, url: widget.photo, size: 40),
        ),
      ),
      if (widget.otherUserId.isNotEmpty)
        IconButton(
          key: const Key('chat_safetyMenu'),
          tooltip: context.l10n.dating.reportOrBlock,
          icon: const Icon(Icons.more_vert_rounded),
          onPressed: _openSafety,
        ),
    ],
  );

  Widget _thread(BuildContext context, ChatState state) {
    final intro = ChatIntro(name: widget.title, photo: widget.photo);
    final msgs = state.messages;
    if (msgs.isEmpty) {
      return switch (state.status) {
        ChatStatus.initial || ChatStatus.loading => const ChatSkeleton(),
        ChatStatus.failure => ReloadWidget(
          errorMessage: state.failure == null
              ? context.l10n.common.somethingBroke
              : datingFailureMessage(state.failure!, context.l10n),
          onReload: () => context.read<ChatBloc>().add(
            ChatOpened(
              conversationId: state.conversationId,
              myUserId: state.myUserId,
            ),
          ),
        ),
        // Their portrait, large, and the questions above the message box.
        ChatStatus.ready => LayoutBuilder(
          builder: (_, box) => SingleChildScrollView(
            reverse: true,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.lg,
                    ),
                    child: ChatCover(
                      name: widget.title,
                      photo: widget.photo,
                      // What the questions leave free.
                      height:
                          (box.maxHeight -
                                  MediaQuery.textScalerOf(context).scale(315))
                              .clamp(170, 420),
                    ),
                  ),
                  ChatStarters(onPick: _useStarter),
                ],
              ),
            ),
          ),
        ),
      };
    }
    return ListView.builder(
      key: const Key('chat_list'),
      controller: _scroll,
      // Newest at the bottom, and the list stays there as messages arrive.
      reverse: true,
      padding: ChatBubble.listPadding,
      itemCount: msgs.length + 1,
      itemBuilder: (_, i) {
        if (i == msgs.length) return intro;
        final at = msgs.length - 1 - i;
        final m = msgs[at];
        return ChatBubble(
          key: ValueKey(m.id),
          text: m.text,
          mine: m.fromMe,
          sending: m.isLocal,
          // Mine pops in when I send it, not again when the server answers.
          arrives: i == 0 && (!m.fromMe || m.isLocal),
          joinsAbove: at > 0 && msgs[at - 1].fromMe == m.fromMe,
          joinsBelow: at < msgs.length - 1 && msgs[at + 1].fromMe == m.fromMe,
        );
      },
    );
  }
}
