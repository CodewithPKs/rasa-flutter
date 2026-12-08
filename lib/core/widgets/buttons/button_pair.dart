import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';

/// Two buttons side by side, or stacked when their words would not fit.
class ButtonPair extends StatelessWidget {
  const ButtonPair({super.key, required this.children, this.minWidth = 150});

  final List<Widget> children;

  /// What one button needs at normal text size.
  final double minWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final each = (box.maxWidth - AppSpace.md) / children.length;
      if (each < MediaQuery.textScalerOf(context).scale(minWidth)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpace.sm,
          children: children,
        );
      }
      return Row(
        spacing: AppSpace.md,
        children: [for (final c in children) Expanded(child: c)],
      );
    },
  );
}
