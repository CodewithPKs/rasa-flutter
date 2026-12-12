import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/shell_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/rasa_mark.dart';

/// The app's five places, in the order of the bar. Discover is the middle.
enum ShellTab { explore, bookings, discover, messages, profile }

/// The bottom navigation: a dark bar floating over the page, its upper edge
/// drawn like an upper lip, with Discover as a glowing pair of lips resting in
/// it. A drop of fire slides to whichever other place is open.
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.current, required this.onTap});

  final ShellTab current;
  final ValueChanged<ShellTab> onTap;

  static const double _bar = 66;

  /// How far the middle button rises above the bar.
  static const double _rise = 24;
  static const double _side = 14;
  static const double _button = 62;

  /// A place's icon, and its icon while open. The side bar shares them.
  static (IconData, IconData) icons(ShellTab tab) => switch (tab) {
    ShellTab.explore => (Icons.explore_outlined, Icons.explore_rounded),
    ShellTab.bookings => (
      Icons.confirmation_number_outlined,
      Icons.confirmation_number_rounded,
    ),
    ShellTab.discover => (
      Icons.favorite_border_rounded,
      Icons.favorite_rounded,
    ),
    ShellTab.messages => (
      Icons.chat_bubble_outline_rounded,
      Icons.chat_bubble_rounded,
    ),
    ShellTab.profile => (Icons.person_outline_rounded, Icons.person_rounded),
  };

  /// A place's name. The side bar shares it.
  static String label(ShellTab tab, ShellStrings words) => switch (tab) {
    ShellTab.explore => words.explore,
    ShellTab.bookings => words.bookings,
    ShellTab.discover => words.discover,
    ShellTab.messages => words.messages,
    ShellTab.profile => words.profile,
  };

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.shell;
    final colors = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);

    void tap(ShellTab tab) {
      if (tab != current) HapticFeedback.selectionClick();
      onTap(tab);
    }

    // The page fades out under the bar instead of being cut by it.
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.surface.withValues(alpha: 0),
            colors.surface.withValues(alpha: 0.92),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppSpace.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: SizedBox(
              height: _bar + _rise,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _LipBarPainter(
                          fill: tones.bar,
                          edge: tones.art.pink.withValues(alpha: 0.35),
                          top: _rise,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: _rise,
                    height: _bar,
                    child: _Drop(current: current),
                  ),
                  Positioned.fill(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final tab in ShellTab.values)
                          Expanded(
                            child: _Place(
                              key: Key('nav_${tab.name}'),
                              label: label(tab, words),
                              icons: icons(tab),
                              on: tab == current,
                              middle: tab == ShellTab.discover,
                              height: tab == ShellTab.discover
                                  ? _bar + _rise
                                  : _bar,
                              onTap: () => tap(tab),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The fire behind the open place's icon. It stretches while it travels, and
/// shrinks away under the middle button when Discover is open.
class _Drop extends StatelessWidget {
  const _Drop({required this.current});

  final ShellTab current;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final hidden = current == ShellTab.discover;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: current.index.toDouble()),
      duration: AppMotion.of(context, AppMotion.page),
      curve: Curves.easeInOutCubic,
      builder: (context, at, _) {
        final travel = (current.index - at).abs().clamp(0.0, 1.0);
        return Align(
          alignment: Alignment(at / (ShellTab.values.length - 1) * 2 - 1, -1),
          child: FractionallySizedBox(
            widthFactor: 1 / ShellTab.values.length,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                heightFactor: 1,
                child: AnimatedScale(
                  scale: hidden ? 0 : 1,
                  duration: AppMotion.of(context, AppMotion.change),
                  child: Container(
                    width: 46 + 18 * travel,
                    height: 32 - 10 * travel,
                    decoration: BoxDecoration(
                      gradient: tones.art.fire,
                      borderRadius: AppRadius.fullAll,
                      boxShadow: tones.glow,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({
    super.key,
    required this.label,
    required this.icons,
    required this.on,
    required this.middle,
    required this.height,
    required this.onTap,
  });

  final String label;
  final (IconData, IconData) icons;
  final bool on;
  final bool middle;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final ink = tones.art.champagne;
    final (icon, selectedIcon) = icons;
    final quick = AppMotion.of(context, AppMotion.change);
    return Semantics(
      selected: on,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: PressScale(
          child: SizedBox(
            height: height,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (middle)
                  AnimatedScale(
                    scale: on ? 1.06 : 1,
                    duration: quick,
                    curve: AppMotion.curve,
                    child: AnimatedContainer(
                      duration: quick,
                      width: AppNavBar._button,
                      height: AppNavBar._button,
                      alignment: const Alignment(0, 0.35),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: tones.art.fire,
                        border: Border.all(
                          width: 2,
                          color: ink.withValues(alpha: on ? 1 : 0.25),
                        ),
                        boxShadow: tones.glow,
                      ),
                      child: RasaMark(size: 36, color: ink),
                    ),
                  )
                else
                  SizedBox(
                    height: 32,
                    child: Icon(
                      on ? selectedIcon : icon,
                      size: 22,
                      color: on ? tones.onPhoto : ink.withValues(alpha: 0.78),
                    ),
                  ),
                SizedBox(height: middle ? 1 : 3),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: ink.withValues(alpha: on ? 1 : 0.78),
                        fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A stadium whose upper edge swells into a cupid's bow in the middle.
class _LipBarPainter extends CustomPainter {
  const _LipBarPainter({
    required this.fill,
    required this.edge,
    required this.top,
  });

  final Color fill;
  final Color edge;

  /// Where the flat part of the upper edge is.
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final r = (size.height - top) / 2;
    final corner = Radius.circular(r);
    final peak = top - 13;
    final bar = Path()
      ..moveTo(r, top)
      ..lineTo(cx - 92, top)
      ..cubicTo(cx - 66, top, cx - 60, peak, cx - 38, peak)
      ..cubicTo(cx - 22, peak, cx - 14, top + 6, cx, top + 6)
      ..cubicTo(cx + 14, top + 6, cx + 22, peak, cx + 38, peak)
      ..cubicTo(cx + 60, peak, cx + 66, top, cx + 92, top)
      ..lineTo(size.width - r, top)
      ..arcToPoint(Offset(size.width - r, size.height), radius: corner)
      ..lineTo(r, size.height)
      ..arcToPoint(Offset(r, top), radius: corner)
      ..close();
    canvas
      ..drawShadow(bar, fill, 14, false)
      ..drawPath(bar, Paint()..color = fill)
      ..drawPath(
        bar,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = edge,
      );
  }

  @override
  bool shouldRepaint(_LipBarPainter old) =>
      old.fill != fill || old.edge != edge || old.top != top;
}
