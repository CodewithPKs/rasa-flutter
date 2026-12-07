import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/widgets/search/app_search_bar.dart';

import '../../domain/entities/user_location.dart';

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
        const SizedBox(height: 12),
        if (_query.trim().isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              words.popularCities,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
        for (final c in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _CityRow(
              city: c,
              selected: widget.current == c.name,
              onTap: () => widget.onPick(c),
            ),
          ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              words.noCityMatch,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
          ),
      ],
    );
  }
}

class _CityRow extends StatelessWidget {
  const _CityRow({
    required this.city,
    required this.selected,
    required this.onTap,
  });
  final RasaCity city;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('city_${city.name}'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.location_city_rounded, color: AppColors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    city.name,
                    style: const TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  if (city.state.isNotEmpty && city.state != city.name)
                    Text(
                      city.state,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}

/// A sheet to pick one city (e.g. where an event happens). Null if dismissed.
Future<RasaCity?> showCityPicker(BuildContext context, {String? current}) {
  return showModalBottomSheet<RasaCity>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.bg,
    builder: (sheet) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        children: [
          CityList(current: current, onPick: (c) => Navigator.of(sheet).pop(c)),
        ],
      ),
    ),
  );
}
