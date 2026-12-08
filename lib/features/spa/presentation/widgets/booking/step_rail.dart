import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// How far a booking has come: a track that fills with fire while a champagne
/// knob slides from one step's icon to the next. The header says the step in
/// words, so screen readers skip this.
class StepRail extends StatelessWidget {
  const StepRail({super.key, required this.icons, required this.step});

  final List<IconData> icons;

  /// The open one, from 0.
  final int step;

  static const double _height = 44;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    final slide = AppMotion.of(context, const Duration(milliseconds: 450));
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final gap =
              (box.maxWidth - _height) /
              (icons.length == 1 ? 1 : icons.length - 1);
          return Container(
            height: _height,
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: AppRadius.fullAll,
            ),
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: slide,
                  curve: AppMotion.curve,
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: gap * step + _height,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: art.fire,
                      borderRadius: AppRadius.fullAll,
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: slide,
                  curve: AppMotion.curve,
                  left: gap * step + 4,
                  top: 4,
                  width: _height - 8,
                  height: _height - 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: art.champagne,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                for (final (i, icon) in icons.indexed)
                  Positioned(
                    left: gap * i,
                    top: 0,
                    width: _height,
                    height: _height,
                    child: Icon(
                      i < step ? Icons.check_rounded : icon,
                      size: 20,
                      color: i == step
                          ? art.wine
                          : i < step
                          ? tones.onPhoto
                          : colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
