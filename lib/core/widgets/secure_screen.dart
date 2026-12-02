import 'package:flutter/widgets.dart';

import '../services/screen_guard.dart';

/// Blocks screenshots and screen recording while [child] shows people's
/// photos. [active] lets a screen that stays mounted (a tab in an
/// IndexedStack) protect itself only while it is the visible one.
class SecureScreen extends StatefulWidget {
  const SecureScreen({
    super.key,
    required this.child,
    this.active = true,
    this.guard = const ChannelScreenGuard(),
  });

  final Widget child;
  final bool active;

  /// Swap in a fake in tests.
  final ScreenGuard guard;

  @override
  State<SecureScreen> createState() => _SecureScreenState();
}

class _SecureScreenState extends State<SecureScreen> {
  bool _holding = false;

  void _sync({required bool want}) {
    if (want == _holding) return;
    _holding = want;
    want ? widget.guard.hold() : widget.guard.release();
  }

  @override
  void initState() {
    super.initState();
    _sync(want: widget.active);
  }

  @override
  void didUpdateWidget(SecureScreen old) {
    super.didUpdateWidget(old);
    _sync(want: widget.active);
  }

  @override
  void dispose() {
    _sync(want: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
