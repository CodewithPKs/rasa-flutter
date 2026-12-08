import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_tones.dart';

/// Large posters side by side: the open one faces you, its neighbours turn
/// away in depth, and a line of marks under them says which one is open.
class PosterDeck extends StatefulWidget {
  const PosterDeck({
    super.key,
    required this.count,
    required this.height,
    required this.builder,
  });

  final int count;
  final double height;

  /// [turn] is how far poster `index` is from facing you: 0 is open, 1 is one
  /// place to the right. Use it to move a photo inside its frame.
  final Widget Function(BuildContext context, int index, double turn) builder;

  @override
  State<PosterDeck> createState() => _PosterDeckState();
}

class _PosterDeckState extends State<PosterDeck> {
  static const double _share = 0.86;
  final PageController _pages = PageController(viewportFraction: _share);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  double get _page => _pages.hasClients && _pages.position.haveDimensions
      ? _pages.page ?? 0
      : 0;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final colors = Theme.of(context).colorScheme;
    final art = AppTones.of(context).art;
    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _pages,
            clipBehavior: Clip.none,
            itemCount: widget.count,
            itemBuilder: (context, i) => AnimatedBuilder(
              animation: _pages,
              builder: (context, _) {
                final turn = still ? 0.0 : (i - _page).clamp(-1.0, 1.0);
                return Transform(
                  alignment: turn > 0
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateY(-turn * 0.42)
                    ..scaleByDouble(1, 1 - turn.abs() * 0.06, 1, 1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: widget.builder(context, i, turn),
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.count > 1) ...[
          const SizedBox(height: AppSpace.md),
          ExcludeSemantics(
            child: AnimatedBuilder(
              animation: _pages,
              builder: (_, _) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < widget.count; i++)
                    _mark(1 - (i - _page).abs().clamp(0.0, 1.0), colors, art),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  static Widget _mark(double on, ColorScheme colors, HeatColors art) =>
      Container(
        width: 6 + 20 * on,
        height: 6,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          borderRadius: AppRadius.fullAll,
          color: Color.lerp(colors.surfaceContainerHighest, art.pink, on),
        ),
      );
}
