import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';

/// One shortcut of the Profile tab.
typedef MeTile = ({
  Key key,
  IconData icon,
  String title,
  String hint,
  VoidCallback onTap,
});

/// The shortcuts people use most, as tiles two in a row.
class MeTiles extends StatelessWidget {
  const MeTiles({super.key, required this.tiles});

  final List<MeTile> tiles;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < tiles.length; i += 2) ...[
        if (i > 0) const SizedBox(height: AppSpace.md),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Reveal(order: i + 1, child: _Tile(tiles[i])),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: i + 1 < tiles.length
                    ? Reveal(order: i + 2, child: _Tile(tiles[i + 1]))
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

class _Tile extends StatelessWidget {
  const _Tile(this.tile);

  final MeTile tile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    return Semantics(
      button: true,
      child: AppCard(
        key: tile.key,
        padding: EdgeInsets.zero,
        onTap: tile.onTap,
        child: Stack(
          children: [
            Positioned.fill(
              child: HeatPattern(
                color: tones.art.pink.withValues(alpha: 0.16),
                gap: 14,
                lips: 30,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: tones.art.fire,
                          borderRadius: AppRadius.smAll,
                        ),
                        child: Icon(
                          tile.icon,
                          size: 21,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.north_east_rounded,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.md),
                  Text(tile.title, style: theme.textTheme.titleMedium),
                  Text(
                    tile.hint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
