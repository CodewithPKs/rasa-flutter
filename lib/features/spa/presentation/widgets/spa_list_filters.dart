import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/spa_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/sheets/app_picker_sheet.dart';
import 'package:rasa/core/widgets/sheets/option_tile.dart';

import '../../domain/entities/spa.dart';
import '../../domain/utils/spa_sort.dart';
import 'rich/pick_tile.dart';

/// The list's filter chips, in the order shown. Only what the list API
/// tells about a spa: it has no services or prices.
enum SpaFilter {
  all,
  homeVisit,
  couple;

  List<Spa> apply(List<Spa> spas) => switch (this) {
    SpaFilter.all => spas,
    SpaFilter.homeVisit => spas.where((s) => s.homeVisitAvailable).toList(),
    SpaFilter.couple => spas.where((s) => s.coupleFriendly).toList(),
  };
}

/// One row over the spa list: the order (opens a sheet), then the filters.
class SpaListFilters extends StatelessWidget {
  const SpaListFilters({
    super.key,
    required this.filter,
    required this.sort,
    required this.knowsDistance,
    required this.onFilter,
    required this.onSort,
  });

  final SpaFilter filter;
  final SpaSort sort;

  /// Without distances "Nearest" would be a lie, so it reads "Suggested".
  final bool knowsDistance;
  final ValueChanged<SpaFilter> onFilter;
  final ValueChanged<SpaSort> onSort;

  static String _filterLabel(SpaStrings words, SpaFilter filter) =>
      switch (filter) {
        SpaFilter.all => words.filterAll,
        SpaFilter.homeVisit => words.homeVisit,
        SpaFilter.couple => words.filterCouple,
      };

  String _sortLabel(SpaStrings words, SpaSort sort) => switch (sort) {
    SpaSort.nearest => knowsDistance ? words.sortNearest : words.sortSuggested,
    SpaSort.topRated => words.sortTopRated,
  };

  Future<void> _pickSort(BuildContext context) async {
    final picked = await AppPickerSheet.show<SpaSort>(
      context,
      builder: (sheetContext) {
        final words = sheetContext.l10n.spa;
        return AppPickerSheet(
          title: words.sortTitle,
          child: Column(
            children: [
              for (final s in SpaSort.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.sm),
                  child: OptionTile(
                    key: Key('spaList_sort_${s.name}'),
                    label: _sortLabel(words, s),
                    selected: s == sort,
                    onTap: () => Navigator.of(sheetContext).pop(s),
                  ),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null) onSort(picked);
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.spa;
    return SingleChildScrollView(
      key: const Key('spaList_filters'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.page,
        vertical: AppSpace.md,
      ),
      child: Row(
        spacing: AppSpace.sm,
        children: [
          PickPill(
            key: const Key('spaList_sort'),
            icon: Icons.swap_vert_rounded,
            label: _sortLabel(words, sort),
            selected: false,
            onTap: () => _pickSort(context),
          ),
          for (final f in SpaFilter.values)
            PickPill(
              key: Key('spaList_filter_${f.name}'),
              icon: switch (f) {
                SpaFilter.all => null,
                SpaFilter.homeVisit => Icons.home_rounded,
                SpaFilter.couple => Icons.group_rounded,
              },
              label: _filterLabel(words, f),
              selected: filter == f,
              onTap: () => onFilter(f),
            ),
        ],
      ),
    );
  }
}
