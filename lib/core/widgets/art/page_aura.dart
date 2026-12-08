import 'package:flutter/material.dart';

import '../../theme/app_tones.dart';
import 'heat_pattern.dart';

/// The warmth a page opens with: the theme's aura fading into the page, with
/// waves in its corner. `PageHeader` has it; a page or tab without one puts it
/// around the top of its content, or behind it with a [height].
class PageAura extends StatelessWidget {
  const PageAura({super.key, this.child, this.height});

  final Widget? child;

  /// Null takes the child's height.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final tones = AppTones.of(context);
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(surface, tones.aura, 0.85)!, surface],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (box) => LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [surface, surface.withValues(alpha: 0)],
                  stops: const [0, 0.8],
                ).createShader(box),
                child: HeatPattern(
                  color: tones.art.pink.withValues(alpha: 0.3),
                  focus: const Alignment(0.9, -0.9),
                ),
              ),
            ),
            ?child,
          ],
        ),
      ),
    );
  }
}
