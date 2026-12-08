import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/circle_icon_button.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../domain/entities/dost_entities.dart';
import '../../../domain/utils/dost_chat_rules.dart';
import '../../widgets/dost_identity.dart';
import '../bloc/dost_chat_bloc.dart';
import '../utils/dost_failure_message.dart';
import '../widgets/dost_bubble.dart';
import '../widgets/dost_crisis_card.dart';
import '../widgets/dost_lock_banner.dart';
import '../widgets/dost_report_sheet.dart';

/// A private chat with one persona. Screenshots are blocked, and the chat is
/// kept only on this phone (7 days, the last 300 turns).
class DostChatPage extends StatelessWidget {
  const DostChatPage({super.key, required this.persona, this.plus = false});

  final DostPersona persona;

  /// Rasa Plus: the limit banner then doesn't offer Plus.
  final bool plus;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<DostChatBloc>()..add(DostChatOpened(persona, plus: plus)),
      child: SecureScreen(child: _DostChatView(persona: persona)),
    );
  }
}

enum _Menu { clear, change }

class _DostChatView extends StatefulWidget {
  const _DostChatView({required this.persona});
  final DostPersona persona;

  @override
  State<_DostChatView> createState() => _DostChatViewState();
}

class _DostChatViewState extends State<_DostChatView> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final bloc = context.read<DostChatBloc>();
    final text = _input.text.trim();
    if (text.isEmpty || !bloc.state.canSend) return;
    bloc.add(DostMessageSent(text));
    _input.clear();
  }

  /// A message that did not go comes back to the input, ahead of anything
  /// typed since.
  void _putBack(String text) {
    final typed = _input.text.trim();
    _input.text = typed.isEmpty ? text : '$text\n$typed';
    _input.selection = TextSelection.collapsed(offset: _input.text.length);
  }

  void _call(String number) =>
      context.read<DostChatBloc>().add(DostHelplineCalled(number));

  Future<void> _report(int index) async {
    final bloc = context.read<DostChatBloc>();
    if (await DostReportSheet.show(context)) {
      bloc.add(DostReplyReported(index));
    }
  }

  Future<void> _onMenu(_Menu choice) async {
    switch (choice) {
      case _Menu.clear:
        final bloc = context.read<DostChatBloc>();
        final words = context.l10n.dost;
        final clear = await AppInfoSheet.show(
          context,
          title: words.clearChatQuestion,
          message: words.clearChatWarning(widget.persona.name),
          actionLabel: words.clearChatConfirm,
        );
        if (clear) bloc.add(const DostChatCleared());
      case _Menu.change:
        Navigator.of(context).pop();
    }
  }

  void _showNotice(BuildContext context, DostChatState s) {
    final words = context.l10n;
    final text = switch (s.notice) {
      DostChatNotice.failed =>
        s.noticeFailure == null
            ? null
            : dostFailureMessage(s.noticeFailure!, words),
      DostChatNotice.reported => words.dost.reported,
      DostChatNotice.reportFailed => words.dost.reportFailed,
      DostChatNotice.callFailed => words.dost.dialerDidNotOpen(s.calledNumber),
      DostChatNotice.none => null,
    };
    if (text == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<DostChatBloc, DostChatState>(
          listenWhen: (a, b) => a.returnedTick != b.returnedTick,
          listener: (_, s) => _putBack(s.returnedText),
        ),
        BlocListener<DostChatBloc, DostChatState>(
          listenWhen: (a, b) => a.noticeTick != b.noticeTick,
          listener: _showNotice,
        ),
      ],
      child: Scaffold(
        body: Column(
          children: [
            PageHeader(
              title: widget.persona.name,
              subtitle: context.l10n.dost.aiLabel,
              subtitleKey: const Key('dost_aiTag'),
              onBack: () => Navigator.of(context).maybePop(),
              trailing: _menu(),
            ),
            Expanded(
              child: BlocBuilder<DostChatBloc, DostChatState>(
                // Lists are replaced, never changed in place, so `!=` is a
                // cheap "the chat changed" check.
                buildWhen: (a, b) =>
                    a.status != b.status ||
                    a.messages != b.messages ||
                    a.hiddenBubbles != b.hiddenBubbles ||
                    a.typing != b.typing,
                builder: (context, s) =>
                    _ChatList(state: s, onReport: _report, onCall: _call),
              ),
            ),
            BlocBuilder<DostChatBloc, DostChatState>(
              buildWhen: (a, b) =>
                  a.lock != b.lock || a.lockFailure != b.lockFailure,
              builder: (context, s) {
                final why = s.lockFailure;
                if (!s.locked || why == null) return const SizedBox.shrink();
                return DostLockBanner(
                  message: dostFailureMessage(why, context.l10n),
                  offerPlus: s.lock == DostChatLock.limit && !s.plus,
                  onCall: _call,
                );
              },
            ),
            _composer(),
          ],
        ),
      ),
    );
  }

  Widget _menu() {
    return BlocBuilder<DostChatBloc, DostChatState>(
      buildWhen: (a, b) => a.typing != b.typing || a.status != b.status,
      builder: (context, s) {
        final words = context.l10n.dost;
        return PopupMenuButton<_Menu>(
          key: const Key('dost_menu'),
          tooltip: words.chatOptions,
          icon: const Icon(Icons.more_vert_rounded),
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          onSelected: _onMenu,
          itemBuilder: (_) => [
            PopupMenuItem(
              key: const Key('dost_menu_clear'),
              value: _Menu.clear,
              enabled: s.status == DostChatStatus.ready && !s.typing,
              child: Text(words.clearChat),
            ),
            PopupMenuItem(
              key: const Key('dost_menu_change'),
              value: _Menu.change,
              child: Text(words.switchDost),
            ),
          ],
        );
      },
    );
  }

  Widget _composer() {
    return BlocBuilder<DostChatBloc, DostChatState>(
      buildWhen: (a, b) => a.canSend != b.canSend || a.locked != b.locked,
      builder: (context, s) {
        final words = context.l10n.dost;
        final colors = Theme.of(context).colorScheme;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            border: Border(top: BorderSide(color: colors.outlineVariant)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: KeyedSubtree(
                      key: const Key('dost_input'),
                      child:
                          UniversalFormField(
                            fieldType: UFFType.text,
                            label: '',
                            controller: _input,
                            useController: true,
                            onChanged: (_) {},
                          ).build(
                            textInputConfig: TextInputConfig(
                              hintText: s.locked
                                  ? words.inputHintLocked
                                  : words.inputHint,
                              textInputType: TextInputType.multiline,
                              minLines: 1,
                              maxLines: 5,
                              maxLength: kDostMaxTextChars,
                              showCounter: false,
                              enabled: !s.locked,
                            ),
                          ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.xs),
                    child: ValueListenableBuilder(
                      valueListenable: _input,
                      builder: (_, value, _) => CircleIconButton(
                        key: const Key('dost_send'),
                        icon: Icons.send_rounded,
                        tooltip: words.send,
                        size: 48,
                        // Brass only once there is something to send.
                        filled: s.canSend && value.text.trim().isNotEmpty,
                        onPressed: s.canSend ? _send : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The chat, newest at the bottom: a privacy line, the greeting (local
/// only), the saved turns, a crisis card under any flagged reply, and
/// "typing…" while Dost writes.
class _ChatList extends StatelessWidget {
  const _ChatList({
    required this.state,
    required this.onReport,
    required this.onCall,
  });

  static const _padding = EdgeInsets.fromLTRB(
    AppSpace.lg,
    AppSpace.md,
    AppSpace.lg,
    AppSpace.md,
  );

  final DostChatState state;
  final ValueChanged<int> onReport;
  final ValueChanged<String> onCall;

  @override
  Widget build(BuildContext context) {
    if (state.status != DostChatStatus.ready) {
      return const _Loading();
    }
    final persona = state.persona;
    final rows = <Widget>[
      _Opening(name: persona.name),
      if (persona.greeting.isNotEmpty)
        DostBubble(
          key: const Key('dost_greeting'),
          text: persona.greeting,
          mine: false,
        ),
    ];
    final last = state.messages.length - 1;
    for (var i = 0; i <= last; i++) {
      final m = state.messages[i];
      if (m.fromUser) {
        rows.add(DostBubble(key: Key('dost_msg_$i'), text: m.text, mine: true));
        continue;
      }
      final bubbles = m.bubbles;
      final shown = i == last
          ? (bubbles.length - state.hiddenBubbles).clamp(0, bubbles.length)
          : bubbles.length;
      for (var b = 0; b < shown; b++) {
        rows.add(
          DostBubble(
            key: Key('dost_msg_${i}_$b'),
            text: bubbles[b],
            mine: false,
            joinsAbove: b > 0,
            onLongPress: () => onReport(i),
          ),
        );
      }
      if (m.crisis && shown == bubbles.length) {
        rows.add(DostCrisisCard(onCall: onCall));
      }
    }
    if (state.typing) {
      rows.add(
        DostTypingBubble(key: const Key('dost_typing'), name: persona.name),
      );
    }
    return ListView.builder(
      // Newest at the bottom, and the list stays there as bubbles arrive.
      reverse: true,
      padding: _padding,
      itemCount: rows.length,
      itemBuilder: (_, i) => rows[rows.length - 1 - i],
    );
  }
}

/// The top of every chat: the persona's mark, and plainly what this is.
class _Opening extends StatelessWidget {
  const _Opening({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: AppSpace.xs),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          DostMark(initial: name, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              context.l10n.dost.privacyNote,
              key: const Key('dost_privacyNote'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The chat being read from the phone.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Skeletonizer(
        effect: ShimmerEffect(
          baseColor: colors.surfaceContainerHigh,
          highlightColor: colors.surfaceContainerHighest,
        ),
        child: ListView(
          reverse: true,
          padding: _ChatList._padding,
          children: const [
            DostBubble(text: 'xxxxxxxxxxxxxxxxxx', mine: false),
            DostBubble(text: 'xxxxxxxxxxxxxx', mine: true),
            DostBubble(text: 'xxxxxxxxxxxxxxxxxxxxxxxxxx', mine: false),
          ],
        ),
      ),
    );
  }
}
