import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../bloc/spa_list_bloc.dart';
import '../widgets/spa_card.dart';
import 'spa_detail_page.dart';

class SpaListTab extends StatefulWidget {
  const SpaListTab({super.key, required this.city, required this.onCityTap});
  final String city;
  final VoidCallback onCityTap;

  @override
  State<SpaListTab> createState() => _SpaListTabState();
}

class _SpaListTabState extends State<SpaListTab> {
  final _search = TextEditingController();
  int _chip = 0;
  static const _chips = [
    'All',
    'Home visit',
    'Massage',
    'Facial',
    'Couple',
    'Under ₹1,000',
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
      children: [
        Row(
          children: [
            Expanded(child: Text('Spa time 🌿', style: MelaText.h1(context))),
            GestureDetector(
              onTap: widget.onCityTap,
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
                    widget.city,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.fg,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0x12FFFFFF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.search_rounded,
                color: AppColors.muted,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _search,
                  style: const TextStyle(color: AppColors.fg),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (v) => context.read<SpaListBloc>().add(
                    SpaListQueryChanged(city: widget.city, query: v.trim()),
                  ),
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: 'Massage, facial, hair spa…',
                    hintStyle: TextStyle(color: AppColors.muted),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _chips.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) => MelaChip(
              label: _chips[i],
              selected: _chip == i,
              onTap: () => setState(() => _chip = i),
            ),
          ),
        ),
        const SizedBox(height: 16),
        BlocBuilder<SpaListBloc, SpaListState>(
          builder: (context, state) {
            if (state.status == SpaListStatus.loading ||
                state.status == SpaListStatus.initial) {
              return const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                ),
              );
            }
            if (state.status == SpaListStatus.failure) {
              return Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      color: AppColors.muted,
                      size: 40,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      state.failure?.message ?? 'Could not load spas',
                      textAlign: TextAlign.center,
                      style: MelaText.muted(context),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => context.read<SpaListBloc>().add(
                        SpaListRequested(widget.city),
                      ),
                      child: const Text(
                        'Retry',
                        style: TextStyle(color: AppColors.accent),
                      ),
                    ),
                  ],
                ),
              );
            }
            final spas = _applyChip(state);
            if (spas.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Text(
                  'No spas match here yet.',
                  textAlign: TextAlign.center,
                  style: MelaText.muted(context),
                ),
              );
            }
            return Column(
              children: [
                for (var i = 0; i < spas.length; i++) ...[
                  SpaListCard(
                    spa: spas[i],
                    seed: i,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SpaDetailPage(spaId: spas[i].id),
                      ),
                    ),
                  ),
                  if (i != spas.length - 1) const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  List _applyChip(SpaListState state) {
    if (_chips[_chip] == 'Home visit') {
      return state.spas.where((s) => s.homeVisitAvailable).toList();
    }
    if (_chips[_chip] == 'Couple') {
      return state.spas.where((s) => s.coupleFriendly).toList();
    }
    return state.spas;
  }
}
