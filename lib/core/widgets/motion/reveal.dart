import 'package:flutter/material.dart';

import '../../theme/app_tokens.dart';

/// Lets [child] rise and fade in once, when it is first built. Blocks of one
/// screen pass [order] 0, 1, 2… so they arrive one after the other. Still
/// with less motion on.
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child, this.order = 0});

  final Widget child;
  final int order;

  static const int _step = 70;
  static const int _length = 520;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final wait = order.clamp(0, 7) * _step;
    final total = wait + _length;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(wait / total, 1, curve: AppMotion.curve),
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 28 * (1 - t)),
          child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
        ),
      ),
      child: child,
    );
  }
}
