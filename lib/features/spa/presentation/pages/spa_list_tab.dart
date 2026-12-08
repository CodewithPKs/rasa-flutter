import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/search/app_search_bar.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';

import '../../domain/entities/spa.dart';
import '../bloc/spa_list_bloc.dart';
import '../utils/spa_failure_message.dart';
import '../../domain/utils/spa_sort.dart';
import '../widgets/spa_card.dart';
import '../widgets/spa_list_filters.dart';
import '../widgets/spa_skeleton.dart';
import 'spa_detail_page.dart';

/// Licensed spas in the user's city, nearest first. The list comes from the
/// shell's [SpaListBloc], which follows the app-wide location.
class SpaListTab extends StatefulWidget {
  const SpaListTab({super.key, this.showHeader = true});

  /// Whether it shows its own title and location. False inside Explore,
  /// whose header already has them.
  final bool showHeader;

  @override
  State<SpaListTab> createState() => _SpaListTabState();
}

class _SpaListTabState extends State<SpaListTab> {
  SpaFilter _filter = SpaFilter.all;
  SpaSort _sort = SpaSort.nearest;

  void _search(String text) {
    final bloc = context.read<SpaListBloc>();
    final query = text.trim();
    // The keyboard's search button and the pause in typing both land here.
    if (query == bloc.state.query) return;
    final l = context.read<LocationBloc>().state;
    bloc.add(
      SpaListQueryChanged(
        city: l.city,
        query: query,
        lng: l.location?.lng,
        lat: l.location?.lat,
      ),
    );
  }

  void _reload() {
    final l = context.read<LocationBloc>().state;
    context.read<SpaListBloc>().add(
      SpaListRequested(l.city, lng: l.location?.lng, lat: l.location?.lat),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.spa;
    const side = EdgeInsets.symmetric(horizontal: AppSpace.page);
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (widget.showHeader)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              AppSpace.lg,
              AppSpace.page,
              AppSpace.sm,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LocationChip(),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    words.listTitle,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ],
              ),
            ),
          ),
        SliverPadding(
          padding: side.copyWith(top: AppSpace.sm),
          sliver: SliverToBoxAdapter(
            child: KeyedSubtree(
              key: const Key('spaList_search'),
              child: AppSearchBar(
                hintText: words.searchHint,
                initialValue: context.read<SpaListBloc>().state.query,
                onChanged: _search,
                onSubmitted: _search,
              ),
            ),
          ),
        ),
        BlocBuilder<SpaListBloc, SpaListState>(
          builder: (context, state) => SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: SpaListFilters(
                  filter: _filter,
                  sort: _sort,
                  knowsDistance: state.spas.any(
                    (s) => s.distanceMeters != null,
                  ),
                  onFilter: (f) => setState(() => _filter = f),
                  onSort: (s) => setState(() => _sort = s),
                ),
              ),
              SliverPadding(
                padding: side.copyWith(
                  top: AppSpace.sm,
                  bottom: AppSpace.tabBottom,
                ),
                sliver: _results(context, state),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _results(BuildContext context, SpaListState state) {
    final words = context.l10n.spa;
    switch (state.status) {
      case SpaListStatus.initial:
      case SpaListStatus.loading:
        return SliverToBoxAdapter(
          child: SpaSkeleton(
            child: Column(
              children: [
                for (var i = 0; i < 2; i++) ...[
                  SpaListCard(
                    spa: placeholderSpa,
                    aspectRatio: i == 0 ? _leadRatio : _ratio,
                  ),
                  const SizedBox(height: AppSpace.lg),
                ],
              ],
            ),
          ),
        );
      case SpaListStatus.failure:
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.section),
            child: Column(
              children: [
                Text(
                  state.failure == null
                      ? words.listLoadFailed
                      : spaFailureMessage(state.failure!, context.l10n),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpace.lg),
                SecondaryButton(
                  key: const Key('spaList_retry'),
                  label: context.l10n.common.retry,
                  expand: false,
                  height: 48,
                  onPressed: _reload,
                ),
              ],
            ),
          ),
        );
      case SpaListStatus.success:
        final spas = sortSpas(_filter.apply(state.spas), _sort);
        if (spas.isEmpty) return SliverToBoxAdapter(child: _empty(state));
        return SliverList.separated(
          itemCount: spas.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.lg),
          itemBuilder: (context, i) => Reveal(
            key: Key('spaList_${spas[i].id}'),
            order: i.clamp(0, 2),
            child: SpaListCard(
              spa: spas[i],
              aspectRatio: i == 0 ? _leadRatio : _ratio,
              onTap: () => _open(spas[i]),
            ),
          ),
        );
    }
  }

  /// The first spa's photo is taller than the rest.
  static const double _leadRatio = 1.05;
  static const double _ratio = 1.5;

  void _open(Spa spa) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => SpaDetailPage(spaId: spa.id)));

  Widget _empty(SpaListState state) {
    final words = context.l10n.spa;
    final narrowed = _filter != SpaFilter.all;
    if (!narrowed && state.query.isEmpty) {
      return EmptyState(
        padding: const EdgeInsets.only(top: AppSpace.sm),
        title: words.emptyTitle,
        message: words.emptyCity,
        photoAsset: AppAssets.spaPhoto,
      );
    }
    return EmptyState(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.section),
      icon: Icons.search_off_rounded,
      title: words.emptyFilterTitle,
      message: words.emptyFilter,
      actionKey: const Key('spaList_showAll'),
      actionLabel: narrowed ? words.showAll : null,
      onAction: () => setState(() => _filter = SpaFilter.all),
    );
  }
}
