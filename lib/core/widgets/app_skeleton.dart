import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Draws [child], the screen's real widgets with placeholder values, as a
/// quiet skeleton while the page loads. Still when the phone asks for less
/// motion.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Skeletonizer(
        effect: MediaQuery.disableAnimationsOf(context)
            ? SolidColorEffect(color: colors.surfaceContainerHigh)
            : PulseEffect(
                from: colors.surfaceContainerHigh,
                to: colors.surfaceContainerHighest,
              ),
        child: child,
      ),
    );
  }
}
