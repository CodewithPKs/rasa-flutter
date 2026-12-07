import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/safety/domain/entities/safety_entities.dart';
import 'package:rasa/features/safety/presentation/safety_actions/widgets/safety_actions_sheet.dart';

import '../bloc/chat_bloc.dart';
import '../utils/dating_failure_message.dart';

class DatingChatPage extends StatelessWidget {
  const DatingChatPage({
    super.key,
    required this.conversationId,
    required this.title,
    this.otherUserId = '',
  });
  final String conversationId;
  final String title;

  /// The other person — needed to report or block them from here.
  final String otherUserId;

  @override
  Widget build(BuildContext context) {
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
  });
  final String title;
  final String otherUserId;
  final String conversationId;
  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final t = _controller.text.trim();
    if (t.isEmpty) return;
    context.read<ChatBloc>().add(ChatMessageSent(t));
    _controller.clear();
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
      child: _scaffold(context),
    );
  }

  Widget _scaffold(BuildContext context) {
    final words = context.l10n.dating;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          widget.title,
          style: const TextStyle(
            color: AppColors.fg,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.fg),
        actions: [
          if (widget.otherUserId.isNotEmpty)
            IconButton(
              key: const Key('chat_safetyMenu'),
              tooltip: words.reportOrBlock,
              icon: const Icon(Icons.more_vert_rounded, color: AppColors.fg),
              onPressed: _openSafety,
            ),
        ],
      ),
      body: MelaBackground(
        child: Column(
          children: [
            Expanded(
              child: BlocBuilder<ChatBloc, ChatState>(
                builder: (context, state) {
                  if (state.status == ChatStatus.loading ||
                      state.status == ChatStatus.initial) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.accent),
                    );
                  }
                  final msgs = state.messages;
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: msgs.length + 1,
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            words.firstMeetTip,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        );
                      }
                      final m = msgs[i - 1];
                      return Align(
                        alignment: m.fromMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          decoration: BoxDecoration(
                            color: m.fromMe
                                ? AppColors.accent
                                : AppColors.surface2,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(m.fromMe ? 18 : 4),
                              bottomRight: Radius.circular(m.fromMe ? 4 : 18),
                            ),
                          ),
                          child: Text(
                            m.text,
                            style: TextStyle(
                              color: m.fromMe
                                  ? AppColors.accentInk
                                  : AppColors.fg,
                              height: 1.35,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            _composer(context),
          ],
        ),
      ),
    );
  }

  Widget _composer(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        10,
        12,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xF2341143),
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0x12FFFFFF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Center(
                child: TextField(
                  controller: _controller,
                  style: const TextStyle(color: AppColors.fg),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: context.l10n.dating.messageHint,
                    hintStyle: const TextStyle(color: AppColors.muted),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _send,
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send_rounded,
                color: AppColors.accentInk,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
