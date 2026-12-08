import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/rasa_mark.dart';

/// Plus as an invitation: a champagne card that slides out of an envelope
/// once, sealed with a heart.
class PlusInvitation extends StatelessWidget {
  const PlusInvitation({super.key});

  static const double _pocket = 92;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final art = tones.art;
    return ClipRect(
      clipper: const _AboveOnly(),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _pocket + 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: art.wine,
                borderRadius: AppRadius.lgAll,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              0,
              AppSpace.page,
              AppSpace.md,
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 1, end: 0),
              duration: AppMotion.of(
                context,
                const Duration(milliseconds: 1100),
              ),
              curve: const Interval(0.15, 1, curve: AppMotion.curve),
              builder: (_, t, child) =>
                  Transform.translate(offset: Offset(0, 150 * t), child: child),
              child: const _Card(bottom: _pocket - AppSpace.md),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _pocket,
            child: ClipPath(
              clipper: const _PocketClipper(),
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: art.fire),
                child: HeatPattern(
                  color: tones.onPhoto.withValues(alpha: 0.2),
                  focus: const Alignment(0, 0.1),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: _pocket * 0.5 - 34,
            child: Center(
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: art.wine,
                  border: Border.all(color: art.champagne, width: 2),
                ),
                child: Icon(
                  Icons.favorite_rounded,
                  size: 24,
                  color: art.champagne,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.bottom});

  /// The part of the card that stays in the envelope.
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final words = context.l10n.plus;
    final art = AppTones.of(context).art;
    final line = Border.all(color: art.wine.withValues(alpha: 0.55));
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: art.champagne,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: art.wine.withValues(alpha: 0.2)),
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(AppSpace.md, 6, AppSpace.md, bottom),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md - 6),
          border: line,
        ),
        child: Column(
          children: [
            const RasaMark(size: 46),
            Text(
              words.fromPrice,
              textAlign: TextAlign.center,
              style: text.headlineLarge?.copyWith(
                height: 1.15,
                color: art.wine,
                fontFeatures: const [FontFeature.liningFigures()],
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              words.cancelAnyTime,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: art.wine),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hides what would stick out under the envelope while the card comes up.
class _AboveOnly extends CustomClipper<Rect> {
  const _AboveOnly();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-40, -40, size.width + 40, size.height);

  @override
  bool shouldReclip(_AboveOnly oldClipper) => false;
}

/// The front of an open envelope: its upper edge dips to the middle.
class _PocketClipper extends CustomClipper<Path> {
  const _PocketClipper();

  @override
  Path getClip(Size size) {
    const r = Radius.circular(AppRadius.lg);
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.44, h * 0.46)
      ..quadraticBezierTo(w / 2, h * 0.54, w * 0.56, h * 0.46)
      ..lineTo(w, 0)
      ..lineTo(w, h - r.y)
      ..arcToPoint(Offset(w - r.x, h), radius: r)
      ..lineTo(r.x, h)
      ..arcToPoint(Offset(0, h - r.y), radius: r)
      ..close();
  }

  @override
  bool shouldReclip(_PocketClipper oldClipper) => false;
}
