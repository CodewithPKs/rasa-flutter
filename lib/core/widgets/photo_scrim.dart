import 'package:flutter/material.dart';

import '../theme/app_tones.dart';

/// The one gradient the app allows: a neutral shade over a photo so the text
/// on it stays readable. Put it between the photo and the text in a `Stack`.
class PhotoScrim extends StatelessWidget {
  const PhotoScrim({super.key, this.top = false, this.strength = 0.82});

  /// Also shade the top edge, for buttons or a status bar there.
  final bool top;

  /// How dark the bottom edge gets, 0 to 1.
  final double strength;

  @override
  Widget build(BuildContext context) {
    final shade = AppTones.of(context).photoShade;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.24, 0.5, 1],
            colors: [
              shade.withValues(alpha: top ? 0.42 : 0),
              shade.withValues(alpha: 0),
              shade.withValues(alpha: strength * 0.4),
              shade.withValues(alpha: strength),
            ],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
