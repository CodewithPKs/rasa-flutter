import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/app_tones.dart';
import 'art/deco_pattern.dart';
import 'art/heat_pattern.dart';

enum _Texture { waves, fans, rings }

/// A deep wine surface with a texture, the same in both themes. Titles on it
/// are `art.champagne`, text is `onPhoto`.
class WinePanel extends StatelessWidget {
  /// With waves in its corner. Whatever is inside reads the dark theme, so
  /// every widget of the kit is legible on it.
  const WinePanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.page),
    this.shape = const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
    this.focus = const Alignment(1.4, -1.6),
    this.shadow = true,
  }) : _texture = _Texture.waves,
       hot = false,
       lit = 0;

  /// With small fans, like hotel wallpaper: spa, booking and review screens.
  /// [hot] fills it with fire instead of wine.
  const WinePanel.fans({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.lg),
    this.shape = const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
    this.hot = false,
  }) : _texture = _Texture.fans,
       focus = Alignment.center,
       shadow = true,
       lit = 0;

  /// With calm rings spreading from [focus], and no lips: safety and
  /// verification screens.
  const WinePanel.rings({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.page),
    this.focus = const Alignment(0.85, 0),
    this.lit = 0,
  }) : _texture = _Texture.rings,
       shape = const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
       shadow = true,
       hot = false;

  final Widget child;
  final EdgeInsetsGeometry padding;
  final ShapeBorder shape;

  /// Where the waves or rings start; outside the panel only they show.
  final Alignment focus;
  final bool shadow;
  final bool hot;

  /// How many of the rings glow, from the middle out: 0 none, 1 all.
  final double lit;
  final _Texture _texture;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final art = tones.art;
    final texture = switch (_texture) {
      _Texture.waves => HeatPattern(
        color: art.pink.withValues(alpha: 0.3),
        focus: focus,
      ),
      _Texture.fans => DecoPattern(
        color: hot
            ? tones.onPhoto.withValues(alpha: 0.16)
            : art.champagne.withValues(alpha: 0.1),
      ),
      _Texture.rings => CustomPaint(
        painter: _Rings(
          focus: focus,
          lit: lit,
          quiet: art.pink.withValues(alpha: 0.26),
          bright: art.champagne,
        ),
      ),
    };
    final panel = Material(
      color: art.wine,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: hot ? art.fire : null),
        child: Stack(
          children: [
            Positioned.fill(child: texture),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: !shadow
            ? null
            : hot
            ? tones.glow
            : tones.lifted,
      ),
      child: _texture == _Texture.waves
          ? Theme(data: AppTheme.dark, child: panel)
          : panel,
    );
  }
}

/// Plain circles, so these pages carry no lips.
class _Rings extends CustomPainter {
  const _Rings({
    required this.focus,
    required this.lit,
    required this.quiet,
    required this.bright,
  });

  final Alignment focus;
  final double lit;
  final Color quiet;
  final Color bright;

  static const double _gap = 18;

  @override
  void paint(Canvas canvas, Size size) {
    final at = focus.alongSize(size);
    final count = (size.longestSide / _gap).ceil() + 1;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    for (var i = 1; i <= count; i++) {
      final glows = lit > 0 && i <= count * lit;
      canvas.drawCircle(
        at,
        _gap * i + 14,
        line
          ..color = glows
              // Weaker further out, so the words on them stay readable.
              ? bright.withValues(alpha: 0.7 - 0.45 * i / count)
              : quiet,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Rings old) =>
      old.lit != lit || old.focus != focus || old.quiet != quiet;
}
