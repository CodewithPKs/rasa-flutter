import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/search/app_search_bar.dart';
import 'package:rasa/core/widgets/sheets/app_picker_sheet.dart';

import '../../domain/entities/user_location.dart';
import 'city_tiles.dart';

/// Every Indian city Rasa covers: a search box, the big cities first, then
/// whatever matches what's typed (city or state).
class CityList extends StatefulWidget {
  const CityList({super.key, required this.current, required this.onPick});

  final String? current;
  final ValueChanged<RasaCity> onPick;

  @override
  State<CityList> createState() => _CityListState();
}

class _CityListState extends State<CityList> {
  String _query = '';

  List<RasaCity> get _shown {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      final popular = kRasaCities.take(kPopularCityCount).toList();
      // Keep the person's own city visible even if it isn't a big one.
      final mine = widget.current == null ? null : cityNamed(widget.current!);
      if (mine != null && !popular.contains(mine)) popular.insert(0, mine);
      return popular;
    }
    final hits = kRasaCities
        .where(
          (c) =>
              c.name.toLowerCase().contains(q) ||
              c.state.toLowerCase().contains(q),
        )
        .toList();
    // Names starting with the query first ("Bho" → Bhopal before Rishikesh).
    hits.sort((a, b) {
      final aw = a.name.toLowerCase().startsWith(q) ? 0 : 1;
      final bw = b.name.toLowerCase().startsWith(q) ? 0 : 1;
      return aw != bw ? aw - bw : a.name.compareTo(b.name);
    });
    return hits;
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    final words = context.l10n.location;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyedSubtree(
          key: const Key('cityList_search'),
          child: AppSearchBar(
            hintText: words.searchCity,
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        if (_query.trim().isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: Text(
              words.popularCities,
              style: theme.textTheme.titleSmall?.copyWith(color: muted),
            ),
          ),
        CityTiles(
          cities: shown,
          current: widget.current,
          onPick: widget.onPick,
          even: _query.trim().isNotEmpty,
        ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
            child: Text(
              words.noCityMatch,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
      ],
    );
  }
}

/// A sheet to pick one city (e.g. where an event happens). Null if dismissed.
Future<RasaCity?> showCityPicker(BuildContext context, {String? current}) {
  return AppPickerSheet.show<RasaCity>(
    context,
    builder: (sheet) => AppPickerSheet(
      title: sheet.l10n.location.chooseCity,
      child: CityListFrame(
        child: CityList(
          current: current,
          onPick: (c) => Navigator.of(sheet).pop(c),
        ),
      ),
    ),
  );
}

/// Keeps a sheet with a [CityList] tall, so it does not jump while a search
/// shortens the list.
class CityListFrame extends StatelessWidget {
  const CityListFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: MediaQuery.sizeOf(context).height * 0.6,
    ),
    child: child,
  );
}
