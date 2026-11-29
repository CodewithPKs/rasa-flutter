import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';
import 'package:rasa/features/spa/presentation/pages/spa_detail_page.dart';
import 'package:rasa/features/spa/presentation/widgets/spa_card.dart';
import 'package:rasa/features/plus/presentation/pages/stays_page.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.city,
    required this.onCityTap,
    required this.onGoTab,
  });

  final String city;
  final VoidCallback onCityTap;
  final ValueChanged<int> onGoTab;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: onCityTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.place_rounded,
                    size: 16,
                    color: AppColors.fg,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    city,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.fg,
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: AppColors.fg,
                  ),
                ],
              ),
            ),
            const Spacer(),
            _iconBtn(Icons.shield_outlined, () {}),
            const SizedBox(width: 10),
            _iconBtn(Icons.chat_bubble_outline_rounded, () => onGoTab(2)),
          ],
        ),
        const SizedBox(height: 18),
        Text('Kya scene hai? 😎', style: MelaText.h1(context)),
        const SizedBox(height: 4),
        Text('Aaj ka plan banao', style: MelaText.muted(context)),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _tile(
                color: AppColors.pink,
                shadow: AppColors.pinkDeep,
                icon: Icons.favorite_rounded,
                title: 'Match dhoondo',
                sub: 'Naye log aapke paas',
                onTap: () => onGoTab(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _tile(
                color: const Color(0xFF4A1E7A),
                shadow: const Color(0xFF2A0E3F),
                icon: Icons.spa_rounded,
                title: 'Spa time',
                sub: '$city mein from ₹599',
                onTap: () => onGoTab(1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _tile(
          color: const Color(0xFFC2185B),
          shadow: const Color(0xFF7B1E3C),
          icon: Icons.confirmation_number_rounded,
          title: 'Party scene',
          sub: 'Mixers aur parties, Indore + Bhopal',
          onTap: () => onGoTab(3),
          wide: true,
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: 'Spas near you',
          actionLabel: 'See all',
          onAction: () => onGoTab(1),
        ),
        const SizedBox(height: 12),
        _spasRail(),
        const SizedBox(height: 20),
        MelaCard(
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const StaysPage())),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.king_bed_rounded,
                  color: AppColors.gold,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Couple stays from ₹1,499',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.fg,
                      ),
                    ),
                    Text(
                      'For matched, verified couples on Plus',
                      style: MelaText.muted(context, size: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ],
    );
  }

  Widget _spasRail() {
    return BlocBuilder<SpaListBloc, SpaListState>(
      builder: (context, state) {
        if (state.status == SpaListStatus.loading ||
            state.status == SpaListStatus.initial) {
          return const SizedBox(
            height: 210,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            ),
          );
        }
        if (state.status == SpaListStatus.failure) {
          return MelaCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.cloud_off_rounded, color: AppColors.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    state.failure?.message ?? 'Could not load spas',
                    style: MelaText.muted(context),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      context.read<SpaListBloc>().add(SpaListRequested(city)),
                  child: const Text(
                    'Retry',
                    style: TextStyle(color: AppColors.accent),
                  ),
                ),
              ],
            ),
          );
        }
        if (state.spas.isEmpty) {
          return MelaCard(
            padding: const EdgeInsets.all(16),
            child: Text(
              'No spas in $city yet — check back soon.',
              style: MelaText.muted(context),
            ),
          );
        }
        return SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: state.spas.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => SpaMiniCard(
              spa: state.spas[i],
              seed: i,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SpaDetailPage(spaId: state.spas[i].id),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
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

  Widget _tile({
    required Color color,
    required Color shadow,
    required IconData icon,
    required String title,
    required String sub,
    required VoidCallback onTap,
    bool wide = false,
  }) {
    final content = Container(
      padding: const EdgeInsets.all(18),
      constraints: BoxConstraints(minHeight: wide ? 96 : 150),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: shadow, offset: const Offset(0, 5))],
      ),
      child: wide
          ? Row(
              children: [
                Icon(icon, color: Colors.white, size: 28),
                const SizedBox(width: 16),
                Expanded(child: _tileText(title, sub)),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: Colors.white, size: 28),
                _tileText(title, sub),
              ],
            ),
    );
    return GestureDetector(onTap: onTap, child: content);
  }

  Widget _tileText(String title, String sub) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        sub,
        style: const TextStyle(
          color: Color(0xE6FFFFFF),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}
