import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_art.dart';
import 'package:rasa/core/widgets/art/heat_shapes.dart';

/// The opening, shown once while the saved session is being restored. It
/// takes over from the phone's own splash screen, which shows the same lips in
/// the same place: the lips send out waves of heat, open, and behind them two
/// people come together for a kiss while the name rises. It then calls
/// [onFinished]. Always dark, like the launcher icon.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.onFinished});

  final VoidCallback? onFinished;

  static const Duration length = Duration(milliseconds: 2800);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _opening;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _opening = AnimationController(vsync: this, duration: SplashPage.length);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      // The finished picture, held just long enough to be read.
      _opening.value = 1;
      Future<void>.delayed(const Duration(milliseconds: 600), () {
        if (mounted) widget.onFinished?.call();
      });
      return;
    }
    _opening.forward().whenComplete(() => widget.onFinished?.call());
  }

  @override
  void dispose() {
    _opening.dispose();
    super.dispose();
  }

  /// How far the part from [begin] to [end] of the opening has come.
  double _part(double begin, double end, [Curve curve = AppMotion.curve]) =>
      Interval(begin, end, curve: curve).transform(_opening.value);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.dark,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Builder(
          builder: (context) => Scaffold(
            body: AnimatedBuilder(
              animation: _opening,
              builder: (context, _) => _picture(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _picture(BuildContext context) {
    final theme = Theme.of(context);
    final art = AppTones.of(context).art;
    // The lips draw in, then let go of the first wave.
    final beat = math.sin(_part(0, 0.16, Curves.easeInOut) * math.pi);
    final open = _part(0.4, 0.66, Curves.easeInCubic);
    final line = _part(0.78, 0.92);
    // Drawn while the lips are still alone, so nothing waits for it later.
    if (open == 0) _kiss(context, 0).prepare(MediaQuery.sizeOf(context));

    return Stack(
      fit: StackFit.expand,
      children: [
        if (open < 1)
          CustomPaint(
            key: const Key('splash_lips'),
            painter: LipsPainter(
              art,
              progress: kAlwaysDismissedAnimation,
              spread: _part(0.1, 0.52, Curves.easeInOutSine),
              lipsSize: 120 * (1 - 0.14 * beat) * (1 + 16 * open),
            ),
          ),
        if (open > 0)
          ClipPath(
            clipper: _MouthClipper(120 * (1 + 16 * open), open),
            child: CustomPaint(
              key: const Key('splash_kiss'),
              painter: _kiss(context, _part(0.44, 0.9, Curves.easeOutCubic)),
            ),
          ),
        Align(
          alignment: const Alignment(0, 0.68),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _name(theme),
                const SizedBox(height: AppSpace.xs),
                Opacity(
                  opacity: line,
                  child: Transform.translate(
                    offset: Offset(0, 12 * (1 - line)),
                    child: Text(
                      context.l10n.auth.tagline,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: art.champagne,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  KissPainter _kiss(BuildContext context, double together) => KissPainter(
    AppTones.of(context).art,
    progress: AlwaysStoppedAnimation(together),
    focus: const Alignment(0, -0.24),
    pixelRatio: MediaQuery.devicePixelRatioOf(context),
  );

  /// Each letter rises from behind its own baseline, a beat after the last.
  Widget _name(ThemeData theme) {
    const name = 'Relaxxify';
    final style = theme.textTheme.displayLarge?.copyWith(
      fontSize: 96,
      height: 1.2,
      color: AppTones.of(context).onPhoto,
    );
    return Semantics(
      header: true,
      label: name,
      excludeSemantics: true,
      child: FittedBox(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < name.length; i++)
              ClipRect(
                clipper: const _LetterClipper(),
                child: FractionalTranslation(
                  translation: Offset(
                    0,
                    1.3 * (1 - _part(0.6 + i * 0.018, 0.8 + i * 0.018)),
                  ),
                  child: Text(name[i], style: style),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Hides a letter below its line but not beside it: italics lean out of their
/// own box, and the tail of the f hangs under it.
class _LetterClipper extends CustomClipper<Rect> {
  const _LetterClipper();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, 0, size.width * 2, size.height * 1.3);

  @override
  bool shouldReclip(_LetterClipper old) => false;
}

/// The open mouth: the space of the lips, and everything once [open] is 1.
class _MouthClipper extends CustomClipper<Path> {
  const _MouthClipper(this.size, this.open);

  /// The lips' box in pixels.
  final double size;
  final double open;

  @override
  Path getClip(Size area) {
    if (open >= 1) return Path()..addRect(Offset.zero & area);
    final scale = size / 120;
    final place = Matrix4.translationValues(area.width / 2, area.height / 2, 0)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-60, -60 + 17 * open, 0, 1);
    // What lies between the lips, from corner to corner.
    final gap = Path()
      ..moveTo(10, 40)
      ..cubicTo(40, 28, 80, 28, 110, 40)
      ..cubicTo(80, 56, 40, 56, 10, 40)
      ..close();
    Path join(Path a, Path b) => Path.combine(PathOperation.union, a, b);
    return join(join(upperLip, gap), lowerLip).transform(place.storage);
  }

  @override
  bool shouldReclip(_MouthClipper old) => old.size != size || old.open != open;
}
