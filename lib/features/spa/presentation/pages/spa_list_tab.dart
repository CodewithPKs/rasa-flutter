import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/spa_strings.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';

import '../../domain/entities/spa.dart';
import '../bloc/spa_list_bloc.dart';
import '../utils/spa_failure_message.dart';
import '../widgets/spa_card.dart';
import 'spa_detail_page.dart';

/// The list's filter chips, in the order shown.
enum _SpaFilter { all, homeVisit, massage, facial, couple, under1000 }

/// Licensed spas in the user's city, nearest first. The list comes from the
/// shell's [SpaListBloc], which follows the app-wide location.
class SpaListTab extends StatefulWidget {
  const SpaListTab({super.key});

  @override
  State<SpaListTab> createState() => _SpaListTabState();
}

class _SpaListTabState extends State<SpaListTab> {
  final _search = TextEditingController();
  _SpaFilter _filter = _SpaFilter.all;

  /// The words on each filter chip.
  static String _filterLabel(SpaStrings words, _SpaFilter filter) =>
      switch (filter) {
        _SpaFilter.all => words.filterAll,
        _SpaFilter.homeVisit => words.homeVisit,
        _SpaFilter.massage => words.filterMassage,
        _SpaFilter.facial => words.filterFacial,
        _SpaFilter.couple => words.filterCouple,
        _SpaFilter.under1000 => words.filterUnder1000,
      };

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.spa;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
      children: [
        Row(
          children: [
            Expanded(child: Text(words.listTitle, style: MelaText.h1(context))),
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
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: words.searchHint,
                    hintStyle: const TextStyle(color: AppColors.muted),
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
            key: const Key('spaList_filters'),
            scrollDirection: Axis.horizontal,
            itemCount: _SpaFilter.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final filter = _SpaFilter.values[i];
              return MelaChip(
                key: Key('spaList_filter_${filter.name}'),
                label: _filterLabel(words, filter),
                selected: _filter == filter,
                onTap: () => setState(() => _filter = filter),
              );
            },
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
                      state.failure == null
                          ? words.listLoadFailed
                          : spaFailureMessage(state.failure!, context.l10n),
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
                      child: Text(
                        context.l10n.common.retry,
                        style: const TextStyle(color: AppColors.accent),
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
                  words.emptyFilter,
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

  // Only "Home visit" and "Couple" narrow the list for now.
  List<Spa> _applyChip(SpaListState state) => switch (_filter) {
    _SpaFilter.homeVisit =>
      state.spas.where((s) => s.homeVisitAvailable).toList(),
    _SpaFilter.couple => state.spas.where((s) => s.coupleFriendly).toList(),
    _ => state.spas,
  };
}
