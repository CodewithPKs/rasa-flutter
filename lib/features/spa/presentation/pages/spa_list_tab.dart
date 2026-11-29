import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';

import '../bloc/spa_list_bloc.dart';
import '../widgets/spa_card.dart';
import 'spa_detail_page.dart';

/// Licensed spas in the user's city, nearest first. The list comes from the
/// shell's [SpaListBloc], which follows the app-wide location.
class SpaListTab extends StatefulWidget {
  const SpaListTab({super.key});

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
            const LocationChip(),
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
                  onSubmitted: (v) {
                    final l = context.read<LocationBloc>().state;
                    context.read<SpaListBloc>().add(
                      SpaListQueryChanged(
                        city: l.city,
                        query: v.trim(),
                        lng: l.location?.lng,
                        lat: l.location?.lat,
                      ),
                    );
                  },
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
                      state.failure?.message ?? 'Spas load nahi hue 😵',
                      textAlign: TextAlign.center,
                      style: MelaText.muted(context),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        final l = context.read<LocationBloc>().state;
                        context.read<SpaListBloc>().add(
                          SpaListRequested(
                            l.city,
                            lng: l.location?.lng,
                            lat: l.location?.lat,
                          ),
                        );
                      },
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
                  'Is filter mein abhi kuch nahi 🙈 — doosra try kar',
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
