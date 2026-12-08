import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';

import '../../domain/entities/user_location.dart';

/// Cities as a wall of posters: in every group of five one is large and its
/// neighbours pack around it, the large one changing sides.
class CityTiles extends StatelessWidget {
  const CityTiles({
    super.key,
    required this.cities,
    required this.current,
    required this.onPick,
    this.even = false,
  });

  final List<RasaCity> cities;
  final String? current;
  final ValueChanged<RasaCity> onPick;

  /// All the same size, for search results.
  final bool even;

  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    final small = 46 + MediaQuery.textScalerOf(context).scale(38);

    Widget tile(int i, {bool large = false}) {
      final poster = _CityTile(
        city: cities[i],
        look: _Look.values[i % _Look.values.length],
        large: large,
        selected: current == cities[i].name,
        onTap: () => onPick(cities[i]),
      );
      return even ? poster : Reveal(order: i, child: poster);
    }

    Widget pair(int i) => SizedBox(
      height: small,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: tile(i)),
          if (i + 1 < cities.length) ...[
            const SizedBox(width: _gap),
            Expanded(child: tile(i + 1)),
          ],
        ],
      ),
    );

    Widget block(int i, {required bool largeFirst}) {
      final big = Expanded(flex: 5, child: tile(i, large: true));
      final stack = Expanded(
        flex: 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: tile(i + 1)),
            const SizedBox(height: _gap),
            Expanded(child: tile(i + 2)),
          ],
        ),
      );
      const gap = SizedBox(width: _gap);
      return SizedBox(
        height: 2 * small + _gap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: largeFirst ? [big, gap, stack] : [stack, gap, big],
        ),
      );
    }

    final rows = <Widget>[];
    var i = 0;
    for (var turn = 0; i < cities.length; turn++) {
      if (!even && turn.isEven && i + 2 < cities.length) {
        rows.add(block(i, largeFirst: turn % 4 == 0));
        i += 3;
      } else {
        rows.add(pair(i));
        i += 2;
      }
    }
    return Column(spacing: _gap, children: rows);
  }
}

/// The surfaces a wall of cities goes through.
enum _Look { fire, wine, champagne, night, card }

class _CityTile extends StatelessWidget {
  const _CityTile({
    required this.city,
    required this.look,
    required this.large,
    required this.selected,
    required this.onTap,
  });

  final RasaCity city;
  final _Look look;
  final bool large;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    final (Color fill, Color ink, Color waves) = switch (look) {
      _Look.fire => (
        art.red,
        tones.onPhoto,
        tones.onPhoto.withValues(alpha: 0.2),
      ),
      _Look.wine => (art.wine, art.champagne, art.pink.withValues(alpha: 0.4)),
      _Look.champagne => (
        art.champagne,
        art.wine,
        art.red.withValues(alpha: 0.2),
      ),
      _Look.night => (
        art.night,
        tones.onPhoto,
        art.pink.withValues(alpha: 0.34),
      ),
      _Look.card => (
        colors.surfaceContainerHighest,
        colors.onSurface,
        tones.accentText.withValues(alpha: 0.24),
      ),
    };
    final hasState = city.state.isNotEmpty && city.state != city.name;
    final edge = selected
        ? BorderSide(color: tones.accentText, width: 3)
        : look == _Look.night
        ? BorderSide(color: colors.outlineVariant)
        : BorderSide.none;

    return PressScale(
      child: MergeSemantics(
        child: Semantics(
          button: true,
          selected: selected,
          child: Material(
            color: fill,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.mdAll,
              side: edge,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: Key('city_${city.name}'),
              onTap: onTap,
              child: Ink(
                decoration: look == _Look.fire
                    ? BoxDecoration(gradient: art.fire)
                    : null,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    HeatPattern(
                      color: waves,
                      focus: large
                          ? const Alignment(0.5, -0.5)
                          : const Alignment(0.95, -0.9),
                      gap: large ? 18 : 12,
                      lips: large ? 72 : 40,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // One word a line, shrinking only if it must.
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.bottomLeft,
                                child: Text(
                                  city.name.replaceAll(' ', '\n'),
                                  style:
                                      (large
                                              ? theme.textTheme.displaySmall
                                              : theme.textTheme.headlineSmall)
                                          ?.copyWith(color: ink, height: 1.1),
                                ),
                              ),
                            ),
                          ),
                          if (hasState)
                            Text(
                              city.state,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: ink,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (selected)
                      Positioned(
                        right: AppSpace.sm,
                        top: AppSpace.sm,
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: ink,
                          child: Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: fill,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
