import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';
import 'package:rasa/features/plus/presentation/pages/plus_page.dart';
import 'package:rasa/features/safety/domain/entities/safety_entities.dart';
import 'package:rasa/features/safety/presentation/safety_actions/widgets/safety_actions_sheet.dart';
import 'package:rasa/features/profile/presentation/builder/builder_catalogue.dart';
import 'package:rasa/features/profile/presentation/widgets/profile_gaps.dart';

import '../../domain/entities/dating_entities.dart';
import '../bloc/discover_bloc.dart';
import '../utils/dating_failure_message.dart';
import 'chats_page.dart';
import 'match_page.dart';

/// The swipe deck. Its [DiscoverBloc] comes from the home shell so opening the
/// tab can re-check the profile gate.
class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key, required this.onCompleteProfile});

  /// Opens the profile builder (owned by the shell).
  final VoidCallback onCompleteProfile;

  @override
  Widget build(BuildContext context) =>
      _DiscoverView(onCompleteProfile: onCompleteProfile);
}

class _DiscoverView extends StatelessWidget {
  const _DiscoverView({required this.onCompleteProfile});
  final VoidCallback onCompleteProfile;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<DiscoverBloc, DiscoverState>(
          listenWhen: (a, b) =>
              a.matchTick != b.matchTick && b.matchedProfile != null,
          listener: (context, state) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DatingMatchPage(
                  profile: state.matchedProfile!,
                  conversationId: state.matchedConversationId,
                ),
              ),
            );
          },
        ),
        BlocListener<DiscoverBloc, DiscoverState>(
          listenWhen: (a, b) => a.noticeTick != b.noticeTick,
          listener: (context, state) async {
            final failure = state.notice;
            if (failure == null) return;
            final msg = datingFailureMessage(failure, context.l10n);
            if (!state.noticeUpsell) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(msg)));
              return;
            }
            final navigator = Navigator.of(context);
            final wantsPlus = await AppInfoSheet.show(
              context,
              title: 'Rasa Plus 👑',
              message: msg,
              icon: Icons.workspace_premium_rounded,
              actionLabel: context.l10n.dating.seePlus,
            );
            if (wantsPlus) {
              navigator.push(
                MaterialPageRoute(builder: (_) => const PlusPage()),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<DiscoverBloc, DiscoverState>(
        builder: (context, state) {
          final words = context.l10n.dating;
          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        words.discoverTitle,
                        style: MelaText.h1(context),
                      ),
                    ),
                    _icon(
                      Icons.chat_bubble_outline_rounded,
                      () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DatingChatsPage(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const LocationChip(),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        words.cityFirst,
                        style: MelaText.muted(context, size: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(child: _deck(context, state)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _deck(BuildContext context, DiscoverState s) {
    if (s.status == DiscoverStatus.loading ||
        s.status == DiscoverStatus.initial) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      );
    }
    void reload() =>
        context.read<DiscoverBloc>().add(DiscoverRequested(city: s.city));
    final words = context.l10n.dating;
    if (s.status == DiscoverStatus.needsProfile) {
      return _ProfileGate(
        completion: s.completion,
        missing: s.missing,
        onComplete: onCompleteProfile,
      );
    }
    if (s.status == DiscoverStatus.failure) {
      final failure = s.failure;
      return _empty(
        context,
        Icons.cloud_off_rounded,
        words.deckErrorTitle,
        failure == null
            ? words.deckErrorHint
            : datingFailureMessage(failure, context.l10n),
        onRetry: reload,
      );
    }
    final p = s.current;
    if (p == null) {
      return _empty(
        context,
        Icons.favorite_rounded,
        words.deckEmptyTitle,
        words.deckEmptyHint,
        onRetry: reload,
      );
    }
    return Column(
      children: [
        Expanded(child: _card(context, p)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _act(
              Icons.replay_rounded,
              AppColors.muted,
              46,
              () => context.read<DiscoverBloc>().add(
                const DiscoverRewindPressed(),
              ),
              key: const Key('discover_rewind'),
            ),
            const SizedBox(width: 14),
            _act(
              Icons.close_rounded,
              AppColors.fg,
              60,
              () => context.read<DiscoverBloc>().add(
                const DiscoverSwiped('pass'),
              ),
            ),
            const SizedBox(width: 20),
            _act(
              Icons.favorite_rounded,
              AppColors.accentInk,
              76,
              () => context.read<DiscoverBloc>().add(
                const DiscoverSwiped('like'),
              ),
              filled: true,
            ),
            const SizedBox(width: 20),
            _act(
              Icons.star_rounded,
              AppColors.accent,
              60,
              () => context.read<DiscoverBloc>().add(
                const DiscoverSwiped('super_like'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _card(BuildContext context, DiscoverProfile p) {
    final words = context.l10n.dating;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.accent, width: 3),
        boxShadow: const [
          BoxShadow(color: Color(0x4D000000), offset: Offset(0, 8)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ArtImage(
            url: p.firstPhoto,
            seed: p.name.length,
            icon: Icons.person_rounded,
            overlay: true,
          ),
          if (p.photosHidden)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                // A long name shrinks the pill instead of overflowing it.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: MelaPill(
                    label: words.photosAfterMatch(p.name),
                    icon: Icons.visibility_off_rounded,
                    tone: PillTone.glass,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 10,
            right: 10,
            child: IconButton(
              key: const Key('discover_safetyMenu'),
              tooltip: words.reportOrBlock,
              style: IconButton.styleFrom(
                backgroundColor: const Color(0x55000000),
              ),
              icon: const Icon(Icons.more_horiz_rounded, color: Colors.white),
              onPressed: () async {
                final bloc = context.read<DiscoverBloc>();
                final messenger = ScaffoldMessenger.of(context);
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
              },
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${p.name}${p.age != null ? ', ${p.age}' : ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (p.verified) ...[
                      const SizedBox(width: 8),
                      Tooltip(
                        message: words.selfieVerified,
                        child: const Icon(
                          Icons.verified_rounded,
                          color: AppColors.leaf,
                          size: 26,
                        ),
                      ),
                    ],
                  ],
                ),
                if (p.job.isNotEmpty)
                  Text(
                    p.job,
                    style: const TextStyle(
                      color: Color(0xDDFFFFFF),
                      fontSize: 13,
                    ),
                  ),
                const SizedBox(height: 8),
                if (p.interests.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final t in p.interests.take(3))
                        MelaPill(label: t, tone: PillTone.glass),
                    ],
                  ),
                if (p.prompts.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0x1FFFFFFF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          promptLabel(
                            context.l10n.profile,
                            p.prompts.first.question,
                          ).toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xBBFFFFFF),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          p.prompts.first.answer,
                          style: const TextStyle(
                            color: Colors.white,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(
    BuildContext context,
    IconData icon,
    String title,
    String sub, {
    VoidCallback? onRetry,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: AppColors.accent, size: 32),
          ),
          const SizedBox(height: 14),
          Text(title, style: MelaText.h3(context), textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            sub,
            style: MelaText.muted(context),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 14),
            MelaButton(
              label: context.l10n.dating.refresh,
              expand: false,
              style: MelaButtonStyle.line,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }

  Widget _act(
    IconData icon,
    Color color,
    double size,
    VoidCallback onTap, {
    bool filled = false,
    Key? key,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: filled ? AppColors.accent : AppColors.surface,
          shape: BoxShape.circle,
          border: filled ? null : Border.all(color: AppColors.line, width: 2),
          boxShadow: [
            BoxShadow(
              color: filled ? AppColors.goldDeep : const Color(0x4D000000),
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: filled ? 32 : 26),
      ),
    );
  }

  Widget _icon(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Icon(icon, color: AppColors.fg, size: 22),
    ),
  );
}

/// "Complete your profile first" — Discover only opens for complete profiles.
class _ProfileGate extends StatelessWidget {
  const _ProfileGate({
    required this.completion,
    required this.missing,
    required this.onComplete,
  });

  final int completion;
  final List<String> missing;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dating;
    final profileWords = context.l10n.profile;
    return SingleChildScrollView(
      child: MelaCard(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.pink,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(color: AppColors.pinkDeep, offset: Offset(0, 5)),
                ],
              ),
              child: const Center(
                child: Text('👀', style: TextStyle(fontSize: 36)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              words.gateTitle,
              style: MelaText.h2(context),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              words.gateBody,
              style: MelaText.muted(context),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  profileWords.yourProfile,
                  style: MelaText.muted(context, size: 12),
                ),
                const Spacer(),
                Text(
                  profileWords.percentDone(completion),
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                key: const Key('discover_gateProgress'),
                value: completion / 100,
                minHeight: 8,
                backgroundColor: AppColors.bg,
                color: AppColors.accent,
              ),
            ),
            if (missing.isNotEmpty) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  words.gateMissing,
                  style: MelaText.muted(context, size: 11),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in missing)
                      MelaPill(
                        label: profileGapLabel(profileWords, m),
                        tone: PillTone.rose,
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            MelaButton(
              key: const Key('discover_completeProfile'),
              label: words.gateAction,
              onPressed: onComplete,
            ),
            const SizedBox(height: 8),
            Text(words.gateTime, style: MelaText.muted(context, size: 12)),
          ],
        ),
      ),
    );
  }
}
