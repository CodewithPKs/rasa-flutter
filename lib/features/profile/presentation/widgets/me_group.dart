import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/app_card.dart';

/// A few related rows of the Profile tab in one card under a small title.
class MeGroup extends StatelessWidget {
  const MeGroup({super.key, required this.title, required this.rows});

  final String title;

  /// `IconListTile`s, which bring 16 px of their own side padding.
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.xl,
        AppSpace.page,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.headlineSmall),
          ),
          const SizedBox(height: AppSpace.sm),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
            child: Column(
              children: [
                for (final row in rows)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: row,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
