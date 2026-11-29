import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../domain/entities/dating_entities.dart';
import '../bloc/discover_bloc.dart';
import 'chats_page.dart';
import 'match_page.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DiscoverBloc>()..add(const DiscoverRequested()),
      child: const _DiscoverView(),
    );
  }
}

class _DiscoverView extends StatelessWidget {
  const _DiscoverView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DiscoverBloc, DiscoverState>(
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
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Discover 💘', style: MelaText.h1(context)),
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
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    _Chip('Indore'),
                    SizedBox(width: 8),
                    _Chip('22–30'),
                    SizedBox(width: 8),
                    _Chip('Verified only'),
                    SizedBox(width: 8),
                    _Chip('Serious dating'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(child: _deck(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _deck(BuildContext context, DiscoverState s) {
    if (s.status == DiscoverStatus.loading ||
        s.status == DiscoverStatus.initial) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      );
    }
    if (s.status == DiscoverStatus.failure) {
      return _empty(
        context,
        Icons.cloud_off_rounded,
        'Could not load people',
        s.failure?.message ?? '',
        onRetry: () =>
            context.read<DiscoverBloc>().add(const DiscoverRequested()),
      );
    }
    final p = s.current;
    if (p == null) {
      return _empty(
        context,
        Icons.favorite_rounded,
        "You've seen everyone for now",
        'New people join every day. Widen your filters to see more.',
        onRetry: () =>
            context.read<DiscoverBloc>().add(const DiscoverRequested()),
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
              child: MelaPill(
                label: '${p.name} ki photos match ke baad',
                icon: Icons.visibility_off_rounded,
                tone: PillTone.glass,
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
                Text(
                  '${p.name}${p.age != null ? ', ${p.age}' : ''}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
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
                          p.prompts.first.question.toUpperCase(),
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
              label: 'Refresh',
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
  }) {
    return GestureDetector(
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

class _Chip extends StatelessWidget {
  const _Chip(this.label);
  final String label;
  @override
  Widget build(BuildContext context) =>
      MelaChip(label: label, selected: false, onTap: () {});
}
