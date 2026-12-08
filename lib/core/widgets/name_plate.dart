import 'package:flutter/material.dart';

import '../theme/app_tones.dart';

/// In place of a large portrait that isn't there: the person's initial in
/// the display font, in the brand's wine and pink.
class NamePlate extends StatelessWidget {
  const NamePlate({
    super.key,
    required this.name,
    this.scale = 0.4,
    this.alignment = Alignment.center,
  });

  final String name;

  /// Height of the letter against the shorter side of the box.
  final double scale;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final art = AppTones.of(context).art;
    final trimmed = name.trim();
    return ColoredBox(
      color: art.wine,
      child: LayoutBuilder(
        builder: (_, box) => Align(
          alignment: alignment,
          child: SizedBox(
            height: box.biggest.shortestSide * scale,
            child: FittedBox(
              child: Text(
                trimmed.isEmpty ? '·' : trimmed.characters.first.toUpperCase(),
                style: theme.textTheme.displayLarge?.copyWith(
                  height: 1,
                  color: art.pink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
