import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_tones.dart';

/// A section title with an optional trailing text action ("See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.actionKey,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Test key for the action.
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 2),
              const _Swash(),
            ],
          ),
        ),
        if (actionLabel != null)
          TextButton(
            key: actionKey,
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppTones.of(context).accentText,
              padding: const EdgeInsets.only(left: AppSpace.md),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(actionLabel!),
                const SizedBox(width: AppSpace.xs),
                const Icon(Icons.arrow_forward_rounded, size: 16),
              ],
            ),
          ),
      ],
    );
  }
}

/// A stroke of lipstick under the title; it draws itself once.
class _Swash extends StatelessWidget {
  const _Swash();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: AppMotion.of(context, const Duration(milliseconds: 700)),
    curve: AppMotion.curve,
    builder: (context, t, _) => CustomPaint(
      size: const Size(64, 8),
      painter: _SwashPainter(t, AppTones.of(context).art),
    ),
  );
}

class _SwashPainter extends CustomPainter {
  const _SwashPainter(this.t, this.art);

  final double t;
  final HeatColors art;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    // Thick where the lipstick lands, thin where it lifts off.
    final stroke = Path()
      ..moveTo(0, 5)
      ..cubicTo(w * 0.22, -1, w * 0.42, 1, w * 0.58, 3)
      ..cubicTo(w * 0.74, 5, w * 0.88, 3, w, 0)
      ..cubicTo(w * 0.86, 7, w * 0.7, 8, w * 0.54, 6.5)
      ..cubicTo(w * 0.36, 5, w * 0.18, 5, 0, 5)
      ..close();
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, -2, w * t, size.height + 4))
      ..drawPath(
        stroke,
        Paint()..shader = art.fire.createShader(Offset.zero & size),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SwashPainter old) => old.t != t;
}
