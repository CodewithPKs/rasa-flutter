import 'package:flutter/material.dart';

import '../../theme/app_tokens.dart';

/// Makes [child] give a little under the finger. It only watches the touch;
/// the tap itself stays with the button or card inside.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down && mounted) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: widget.enabled ? (_) => _set(true) : null,
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _down ? 0.965 : 1,
      duration: AppMotion.of(context, AppMotion.feedback),
      curve: AppMotion.curve,
      child: widget.child,
    ),
  );
}
