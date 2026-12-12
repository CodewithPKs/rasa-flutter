import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/art/heat_art.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';
import 'package:rasa/features/plus/presentation/pages/plus_page.dart';
import 'package:rasa/features/safety/domain/entities/safety_entities.dart';
import 'package:rasa/features/safety/presentation/safety_actions/widgets/safety_actions_sheet.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../../domain/entities/dating_entities.dart';
import '../bloc/discover_bloc.dart';
import '../utils/dating_failure_message.dart';
import '../widgets/deck_frame.dart';
import '../widgets/discover_card.dart';
import '../widgets/profile_gate.dart';
import '../widgets/swipe_deck.dart';
import 'discover_profile_page.dart';
import 'match_page.dart';

/// The swipe deck. Its [DiscoverBloc] comes from the home shell so opening the
/// tab can re-check the profile gate.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key, required this.onCompleteProfile});

  /// Opens the profile builder (owned by the shell).
  final VoidCallback onCompleteProfile;

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final _deck = GlobalKey<SwipeDeckState>();
  final _lean = ValueNotifier(Offset.zero);

  @override
  void dispose() {
    _lean.dispose();
    super.dispose();
  }

  void _showMatch(BuildContext context, DiscoverState state) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DatingMatchPage(
          profile: state.matchedProfile!,
          conversationId: state.matchedConversationId,
        ),
      ),
    );
  }

  Future<void> _showNotice(BuildContext context, DiscoverState state) async {
    final failure = state.notice;
    if (failure == null) return;
    final message = datingFailureMessage(failure, context.l10n);
    if (!state.noticeUpsell) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    final navigator = Navigator.of(context);
    final wantsPlus = await AppInfoSheet.show(
      context,
      title: 'Relaxxify Plus',
      message: message,
      icon: Icons.workspace_premium_outlined,
      actionLabel: context.l10n.dating.seePlus,
    );
    if (wantsPlus) {
      navigator.push(MaterialPageRoute(builder: (_) => const PlusPage()));
    }
  }

  Future<void> _reportOrBlock(DiscoverProfile p) async {
    final bloc = context.read<DiscoverBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final words = context.l10n.dating;
    final outcome = await SafetyActionsSheet.show(
      context,
      targetUserId: p.userId,
      targetName: p.name,
      reportContext: ReportContext.profile,
    );
    if (outcome == null) return;
    bloc.add(DiscoverProfileRemoved(p.userId));
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          outcome.reported ? words.reported : words.blocked(p.name),
        ),
      ),
    );
  }

  Future<void> _openProfile(DiscoverProfile p) async {
    final choice = await DiscoverProfilePage.open(context, p);
    if (choice != null && mounted) _deck.currentState?.decide(choice);
  }

  @override
  Widget build(BuildContext context) {
    // The website leaves swiping to the phone app.
    if (context.inBrowser) {
      return const SingleChildScrollView(
        padding: EdgeInsets.only(bottom: AppSpace.tabBottom),
        child: AppOnlyPanel(feature: AppOnly.dating),
      );
    }
    return MultiBlocListener(
      listeners: [
        BlocListener<DiscoverBloc, DiscoverState>(
          listenWhen: (a, b) =>
              a.matchTick != b.matchTick && b.matchedProfile != null,
          listener: _showMatch,
        ),
        BlocListener<DiscoverBloc, DiscoverState>(
          listenWhen: (a, b) => a.noticeTick != b.noticeTick,
          listener: _showNotice,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              AppSpace.xs,
              AppSpace.lg,
              AppSpace.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      context.l10n.dating.discoverTitle,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                const Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: LocationChip(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<DiscoverBloc, DiscoverState>(builder: _body),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, DiscoverState s) {
    final words = context.l10n.dating;
    void reload() =>
        context.read<DiscoverBloc>().add(DiscoverRequested(city: s.city));

    Widget message(
      String title,
      String hint, {
      IconData? icon,
      HeatScene? art,
    }) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpace.tabBottom),
          child: EmptyState(
            title: title,
            message: hint,
            icon: icon,
            art: art,
            actionLabel: words.refresh,
            onAction: reload,
          ),
        ),
      );
    }

    switch (s.status) {
      case DiscoverStatus.initial:
      case DiscoverStatus.loading:
        return const DeckFrame(
          deck: Skeletonizer(
            child: DiscoverCard(
              profile: DiscoverProfile(
                userId: '',
                name: 'Someone',
                age: 24,
                job: 'What they do for work',
              ),
            ),
          ),
        );
      case DiscoverStatus.needsProfile:
        return ProfileGate(
          completion: s.completion,
          missing: s.missing,
          onComplete: widget.onCompleteProfile,
        );
      case DiscoverStatus.failure:
        return message(
          words.deckErrorTitle,
          s.failure == null
              ? words.deckErrorHint
              : datingFailureMessage(s.failure!, context.l10n),
          icon: Icons.cloud_off_rounded,
        );
      case DiscoverStatus.ready:
    }

    final p = s.current;
    if (p == null) {
      return message(
        words.deckEmptyTitle,
        words.deckEmptyHint,
        art: HeatScene.lips,
      );
    }
    final bloc = context.read<DiscoverBloc>();
    return DeckFrame(
      lean: _lean,
      deck: Reveal(
        child: SwipeDeck(
          key: _deck,
          current: p,
          next: s.next,
          round: s.noticeTick,
          lean: _lean,
          onDecided: (choice) => bloc.add(DiscoverSwiped(choice.api)),
          onOpen: () => _openProfile(p),
          onMenu: () => _reportOrBlock(p),
        ),
      ),
      onRewind: () => bloc.add(const DiscoverRewindPressed()),
      onChoice: (choice) => _deck.currentState?.decide(choice),
    );
  }
}
